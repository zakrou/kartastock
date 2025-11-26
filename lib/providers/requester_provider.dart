import 'package:flutter/foundation.dart';
import '../models/requester_model.dart';
import '../services/requester_service.dart';

class RequesterProvider extends ChangeNotifier {
  final RequesterService _requesterService = RequesterService();

  List<RequesterModel> _requesters = [];
  List<RequesterModel> _searchResults = [];
  bool _isLoading = false;
  String? _error;

  List<RequesterModel> get requesters => _requesters;
  List<RequesterModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Charger tous les demandeurs
  Future<void> loadRequesters() async {
    _setLoading(true);
    _setError(null);

    try {
      _requesters = await _requesterService.getAllRequesters();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Rechercher des demandeurs
  Future<void> searchRequesters(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    try {
      _searchResults = await _requesterService.searchRequesters(query);
      notifyListeners();
    } catch (e) {
      _searchResults = [];
      notifyListeners();
    }
  }

  // Filtrer localement (pour l'autocomplétion rapide)
  List<RequesterModel> filterLocal(String query) {
    if (query.trim().isEmpty) return [];
    
    final lowerQuery = query.toLowerCase();
    return _requesters
        .where((r) => r.name.toLowerCase().contains(lowerQuery))
        .take(10)
        .toList();
  }

  // Créer ou récupérer un demandeur
  Future<RequesterModel?> getOrCreateRequester(String name) async {
    try {
      final requester = await _requesterService.getOrCreateRequester(name);
      
      // Ajouter à la liste locale si nouveau
      if (!_requesters.any((r) => r.id == requester.id)) {
        _requesters.add(requester);
        _requesters.sort((a, b) => a.name.compareTo(b.name));
        notifyListeners();
      }
      
      return requester;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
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