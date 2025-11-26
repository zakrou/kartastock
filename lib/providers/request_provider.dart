import 'package:flutter/foundation.dart';
import '../models/request_model.dart';
import '../services/request_service.dart';

class RequestProvider extends ChangeNotifier {
  final RequestService _requestService = RequestService();

  List<RequestModel> _requests = [];
  bool _isLoading = false;
  String? _error;

  List<RequestModel> get requests => _requests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<RequestModel> get pendingRequests =>
      _requests.where((r) => r.isPending).toList();

  List<RequestModel> get approvedRequests =>
      _requests.where((r) => r.isApproved || r.isPartial).toList();

  List<RequestModel> get rejectedRequests =>
      _requests.where((r) => r.isRejected).toList();

  int get totalRequests => _requests.length;
  int get pendingCount => pendingRequests.length;

  Future<void> loadAllRequests({String? status}) async {
    _setLoading(true);
    _setError(null);

    try {
      _requests = await _requestService.getAllRequests(status: status);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadUserRequests(String userId) async {
    _setLoading(true);
    _setError(null);

    try {
      _requests = await _requestService.getUserRequests(userId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createRequest({
    required String userId,
    required String userName,
    String? department,
    required List<RequestItemModel> items,
    String? note,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final newRequest = await _requestService.createRequest(
        userId: userId,
        userName: userName,
        department: department,
        items: items,
        note: note,
      );

      _requests.insert(0, newRequest);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createAndApproveRequest({
    required String adminId,
    required String adminName,
    required String requesterName,
    required List<RequestItemModel> items,
    String? note,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final newRequest = await _requestService.createAndApproveRequest(
        adminId: adminId,
        adminName: adminName,
        requesterName: requesterName,
        items: items,
        note: note,
      );

      _requests.insert(0, newRequest);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ✨ NOUVELLE MÉTHODE : Approuver avec modifications
  Future<bool> approveRequestWithModifications({
    required String requestId,
    required List<RequestItemModel> modifiedItems,
    String? adminNote,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final updatedRequest = await _requestService.approveRequestWithModifications(
        requestId: requestId,
        modifiedItems: modifiedItems,
        adminNote: adminNote,
      );

      final index = _requests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        _requests[index] = updatedRequest;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> approveRequest({
    required String requestId,
    String? adminNote,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final updatedRequest = await _requestService.approveRequest(
        requestId: requestId,
        adminNote: adminNote,
      );

      final index = _requests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        _requests[index] = updatedRequest;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> rejectRequest({
    required String requestId,
    String? adminNote,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final updatedRequest = await _requestService.rejectRequest(
        requestId: requestId,
        adminNote: adminNote,
      );

      final index = _requests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        _requests[index] = updatedRequest;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadPendingRequests() async {
    return loadAllRequests(status: 'pending');
  }

  Future<int> countPendingRequests() async {
    try {
      return await _requestService.countPendingRequests();
    } catch (e) {
      _setError(e.toString());
      return 0;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}