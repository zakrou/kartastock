import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
import '../models/request_model.dart';
import 'supabase_service.dart';
import 'product_service.dart';

class RequestService {
  final _supabase = SupabaseService.instance;
  final _productService = ProductService();
  final _uuid = const Uuid();

  // Créer une demande avec notification automatique
  Future<RequestModel> createRequest({
    required String userId,
    required String userName,
    String? department,
    required List<RequestItemModel> items,
    String? note,
  }) async {
    return _supabase.handleSupabaseCall(
      () async {
        final updatedItems = <RequestItemModel>[];

        for (var item in items) {
          final product = await _productService.getProductById(item.productId);
          final isAvailable = product.currentQuantity >= item.quantity;

          updatedItems.add(RequestItemModel(
            productId: item.productId,
            productName: item.productName,
            quantity: item.quantity,
            unit: item.unit,
            isAvailable: isAvailable,
          ));
        }

        final requestId = _uuid.v4();
        final now = DateTime.now().toIso8601String();

        final data = {
          'id': requestId,
          'user_id': userId,
          'user_name': userName,
          'department': department,
          'items': updatedItems.map((item) => item.toJson()).toList(),
          'status': 'pending',
          'note': note,
          'created_at': now,
        };

        final response = await _supabase.client
            .from('requests')
            .insert(data)
            .select()
            .single();

        final request = RequestModel.fromJson(response);

        _notifyNewRequest(requestId).catchError((error) {
          debugPrint(
              '⚠️ Notification email échouée pour demande $requestId: $error');
        });

        return request;
      },
      errorMessage: 'Impossible de créer la demande',
    );
  }

  // Créer et approuver directement (pour admin - demandeurs externes)
  Future<RequestModel> createAndApproveRequest({
    required String adminId,
    required String adminName,
    required String requesterName,
    required List<RequestItemModel> items,
    String? note,
  }) async {
    return _supabase.handleSupabaseCall(
      () async {
        final updatedItems = <RequestItemModel>[];

        for (var item in items) {
          final product = await _productService.getProductById(item.productId);

          if (product.currentQuantity < item.quantity) {
            throw Exception(
              'Stock insuffisant pour ${item.productName}. '
              'Disponible: ${product.currentQuantity}, Demandé: ${item.quantity}',
            );
          }

          updatedItems.add(RequestItemModel(
            productId: item.productId,
            productName: item.productName,
            quantity: item.quantity,
            unit: item.unit,
            isAvailable: true,
            approvedQuantity: item.quantity,
            isApproved: true,
          ));
        }

        final requestId = _uuid.v4();
        final now = DateTime.now().toIso8601String();

        final data = {
          'id': requestId,
          'user_id': adminId,
          'user_name': requesterName,
          'department': 'Externe',
          'items': updatedItems.map((item) => item.toJson()).toList(),
          'status': 'pending',
          'note': note,
          'created_at': now,
        };

        await _supabase.client.from('requests').insert(data);

        debugPrint('📝 Demande $requestId créée en pending');

        final updates = {
          'status': 'approved',
          'admin_note': 'Demande créée et validée par $adminName',
          'processed_at': now,
        };

        final response = await _supabase.client
            .from('requests')
            .update(updates)
            .eq('id', requestId)
            .select()
            .single();

        debugPrint('✅ Demande $requestId approuvée automatiquement');

        return RequestModel.fromJson(response);
      },
      errorMessage: 'Impossible de créer la demande',
    );
  }

  Future<void> _notifyNewRequest(String requestId) async {
    try {
      await _supabase.client.functions.invoke(
        'new-request-notifications',
        body: {
          'requestId': requestId,
          'source': 'flutter_app',
        },
      );
      debugPrint('✅ Notification email envoyée pour demande $requestId');
    } catch (e) {
      debugPrint('❌ Erreur notification email: $e');
      rethrow;
    }
  }

  Future<List<RequestModel>> getAllRequests({String? status}) async {
    return _supabase.handleSupabaseCall(
      () async {
        var query = _supabase.client.from('requests').select();

        if (status != null) {
          query = query.eq('status', status);
        }

        final response = await query.order('created_at', ascending: false);

        return (response as List)
            .map((request) => RequestModel.fromJson(request))
            .toList();
      },
      errorMessage: 'Impossible de récupérer les demandes',
    );
  }

  Future<List<RequestModel>> getUserRequests(String userId) async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client
            .from('requests')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false);

        return (response as List)
            .map((request) => RequestModel.fromJson(request))
            .toList();
      },
      errorMessage: 'Impossible de récupérer vos demandes',
    );
  }

  // ✨ NOUVELLE MÉTHODE : Approuver avec modifications
  Future<RequestModel> approveRequestWithModifications({
    required String requestId,
    required List<RequestItemModel> modifiedItems,
    String? adminNote,
  }) async {
    return _supabase.handleSupabaseCall(
      () async {
        // Vérifier le stock pour les articles approuvés
        for (var item in modifiedItems) {
          if (item.isApproved) {
            final product =
                await _productService.getProductById(item.productId);
            final quantityToApprove = item.approvedQuantity ?? item.quantity;

            if (product.currentQuantity < quantityToApprove) {
              throw Exception(
                'Stock insuffisant pour ${item.productName}. '
                'Disponible: ${product.currentQuantity}, Demandé: $quantityToApprove',
              );
            }
          }
        }

        // Déterminer le statut
        final approvedCount =
            modifiedItems.where((item) => item.isApproved).length;
        final totalCount = modifiedItems.length;

        String status;
        if (approvedCount == 0) {
          status = 'rejected';
        } else if (approvedCount == totalCount &&
            !modifiedItems.any((item) => item.wasModified)) {
          status = 'approved';
        } else {
          status = 'partial';
        }

        // Générer la note admin automatique si modifications
        String finalAdminNote = adminNote ?? '';
        final modifications = <String>[];

        for (var item in modifiedItems) {
          if (!item.isApproved) {
            modifications.add('• ${item.productName}: refusé');
          } else if (item.approvedQuantity != null &&
              item.approvedQuantity != item.quantity) {
            modifications.add(
              '• ${item.productName}: ${item.approvedQuantity}/${item.quantity} validé',
            );
          }
        }

        if (modifications.isNotEmpty) {
          final modSummary = modifications.join('\n');
          finalAdminNote = finalAdminNote.isEmpty
              ? 'Modifications:\n$modSummary'
              : '$finalAdminNote\n\nModifications:\n$modSummary';
        }

        final updates = {
          'status': status,
          'items': modifiedItems.map((item) => item.toJson()).toList(),
          'admin_note': finalAdminNote.isEmpty ? null : finalAdminNote,
          'processed_at': DateTime.now().toIso8601String(),
        };

        final response = await _supabase.client
            .from('requests')
            .update(updates)
            .eq('id', requestId)
            .select()
            .single();

        debugPrint('✅ Demande $requestId traitée avec statut: $status');

        return RequestModel.fromJson(response);
      },
      errorMessage: 'Impossible de traiter la demande',
    );
  }

  // Approuver une demande (simple - sans modifications)
  Future<RequestModel> approveRequest({
    required String requestId,
    String? adminNote,
  }) async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client
            .from('requests')
            .select()
            .eq('id', requestId)
            .single();

        final request = RequestModel.fromJson(response);

        // Vérifier et marquer tous les items comme approuvés
        final approvedItems = request.items.map((item) {
          return item.copyWith(
            approvedQuantity: item.quantity,
            isApproved: true,
          );
        }).toList();

        for (var item in approvedItems) {
          final product = await _productService.getProductById(item.productId);
          if (product.currentQuantity < item.quantity) {
            throw Exception(
              'Stock insuffisant pour ${item.productName}. '
              'Disponible: ${product.currentQuantity}, Demandé: ${item.quantity}',
            );
          }
        }

        final updates = {
          'status': 'approved',
          'items': approvedItems.map((item) => item.toJson()).toList(),
          'admin_note': adminNote,
          'processed_at': DateTime.now().toIso8601String(),
        };

        final updatedResponse = await _supabase.client
            .from('requests')
            .update(updates)
            .eq('id', requestId)
            .select()
            .single();

        debugPrint('✅ Demande $requestId approuvée');

        return RequestModel.fromJson(updatedResponse);
      },
      errorMessage: 'Impossible d\'approuver la demande',
    );
  }

  Future<RequestModel> rejectRequest({
    required String requestId,
    String? adminNote,
  }) async {
    return _supabase.handleSupabaseCall(
      () async {
        // Récupérer la demande pour marquer tous les items comme refusés
        final response = await _supabase.client
            .from('requests')
            .select()
            .eq('id', requestId)
            .single();

        final request = RequestModel.fromJson(response);

        final rejectedItems = request.items.map((item) {
          return item.copyWith(
            approvedQuantity: 0,
            isApproved: false,
          );
        }).toList();

        final updates = {
          'status': 'rejected',
          'items': rejectedItems.map((item) => item.toJson()).toList(),
          'admin_note': adminNote,
          'processed_at': DateTime.now().toIso8601String(),
        };

        final updatedResponse = await _supabase.client
            .from('requests')
            .update(updates)
            .eq('id', requestId)
            .select()
            .single();

        debugPrint('❌ Demande $requestId rejetée');

        return RequestModel.fromJson(updatedResponse);
      },
      errorMessage: 'Impossible de rejeter la demande',
    );
  }

  Future<List<RequestModel>> getPendingRequests() async {
    return getAllRequests(status: 'pending');
  }

  Future<int> countPendingRequests() async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client
            .from('requests')
            .select()
            .eq('status', 'pending');

        return (response as List).length;
      },
      errorMessage: 'Impossible de compter les demandes en attente',
    );
  }

  Stream<List<RequestModel>> watchRequests({String? userId}) {
    if (userId != null) {
      return _supabase.client
          .from('requests')
          .stream(primaryKey: ['id'])
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .map((data) =>
              data.map((item) => RequestModel.fromJson(item)).toList());
    } else {
      return _supabase.client
          .from('requests')
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: false)
          .map((data) =>
              data.map((item) => RequestModel.fromJson(item)).toList());
    }
  }
}
