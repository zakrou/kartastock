import 'package:uuid/uuid.dart';
import '../models/product_model.dart';
import 'supabase_service.dart';

class ProductService {
  final _supabase = SupabaseService.instance;
  final _uuid = const Uuid();

  // Récupérer tous les produits
  Future<List<ProductModel>> getAllProducts() async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client
            .from('products')
            .select()
            .order('name', ascending: true);

        return (response as List)
            .map((product) => ProductModel.fromJson(product))
            .toList();
      },
      errorMessage: 'Impossible de récupérer les produits',
    );
  }

  // Récupérer les produits en stock bas
  Future<List<ProductModel>> getLowStockProducts() async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client
            .from('products')
            .select()
            .filter('current_quantity', 'lte', 'alert_threshold')
            .order('current_quantity', ascending: true);

        return (response as List)
            .map((product) => ProductModel.fromJson(product))
            .toList();
      },
      errorMessage: 'Impossible de récupérer les produits en stock bas',
    );
  }

  // Créer un produit
  Future<ProductModel> createProduct({
    required String name,
    String? description,
    required int currentQuantity,
    required int alertThreshold,
    String? unit,
  }) async {
    return _supabase.handleSupabaseCall(
      () async {
        final productId = _uuid.v4();
        final now = DateTime.now().toIso8601String();

        final data = {
          'id': productId,
          'name': name,
          'description': description,
          'current_quantity': currentQuantity,
          'alert_threshold': alertThreshold,
          'unit': unit ?? 'pièce',
          'created_at': now,
          'updated_at': now,
        };

        final response = await _supabase.client
            .from('products')
            .insert(data)
            .select()
            .single();

        return ProductModel.fromJson(response);
      },
      errorMessage: 'Impossible de créer le produit',
    );
  }

  // Mettre à jour un produit
  Future<ProductModel> updateProduct({
    required String productId,
    String? name,
    String? description,
    int? currentQuantity,
    int? alertThreshold,
    String? unit,
  }) async {
    return _supabase.handleSupabaseCall(
      () async {
        final updates = <String, dynamic>{
          'updated_at': DateTime.now().toIso8601String(),
        };

        if (name != null) updates['name'] = name;
        if (description != null) updates['description'] = description;
        if (currentQuantity != null) updates['current_quantity'] = currentQuantity;
        if (alertThreshold != null) updates['alert_threshold'] = alertThreshold;
        if (unit != null) updates['unit'] = unit;

        final response = await _supabase.client
            .from('products')
            .update(updates)
            .eq('id', productId)
            .select()
            .single();

        return ProductModel.fromJson(response);
      },
      errorMessage: 'Impossible de mettre à jour le produit',
    );
  }

  // Supprimer un produit
  Future<void> deleteProduct(String productId) async {
    return _supabase.handleSupabaseCall(
      () async {
        await _supabase.client
            .from('products')
            .delete()
            .eq('id', productId);
      },
      errorMessage: 'Impossible de supprimer le produit',
    );
  }

  // Récupérer un produit par ID
  Future<ProductModel> getProductById(String productId) async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client
            .from('products')
            .select()
            .eq('id', productId)
            .single();

        return ProductModel.fromJson(response);
      },
      errorMessage: 'Impossible de récupérer le produit',
    );
  }

  // Ajuster la quantité d'un produit
  Future<void> adjustQuantity({
    required String productId,
    required int adjustment,
  }) async {
    return _supabase.handleSupabaseCall(
      () async {
        // Récupérer la quantité actuelle
        final product = await getProductById(productId);
        final newQuantity = product.currentQuantity + adjustment;

        if (newQuantity < 0) {
          throw Exception('La quantité ne peut pas être négative');
        }

        await updateProduct(
          productId: productId,
          currentQuantity: newQuantity,
        );
      },
      errorMessage: 'Impossible d\'ajuster la quantité',
    );
  }

  // Écouter les changements de produits en temps réel
  Stream<List<ProductModel>> watchProducts() {
    return _supabase.client
        .from('products')
        .stream(primaryKey: ['id'])
        .order('name')
        .map((data) => data.map((item) => ProductModel.fromJson(item)).toList());
  }
}
