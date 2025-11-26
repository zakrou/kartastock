import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  // Initialiser le provider
  Future<void> initialize() async {
    _setLoading(true);
    try {
      final user = _authService.currentUser;
      if (user != null) {
        _currentUser = await _loadOrCreateUserProfile(user);
      }

      // Écouter les changements d'état d'authentification
      _authService.authStateChanges.listen((AuthState data) {
        _handleAuthStateChange(data);
      });
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Charger ou créer le profil utilisateur
  Future<UserModel> _loadOrCreateUserProfile(User user) async {
    try {
      // Essayer de récupérer le profil existant
      return await _authService.getUserProfile(user.id);
    } catch (e) {
      // Si le profil n'existe pas, le créer
      debugPrint('Profil non trouvé, création en cours... Erreur: $e');

      try {
        // Créer le profil avec des valeurs par défaut
        await Supabase.instance.client.from('users').insert({
          'id': user.id,
          'email': user.email ?? '',
          'full_name': user.email?.split('@')[0] ?? 'Utilisateur',
          'role': 'chef', // Rôle par défaut
          'department': null,
          'created_at': DateTime.now().toIso8601String(),
        });

        // Récupérer le profil nouvellement créé
        return await _authService.getUserProfile(user.id);
      } catch (createError) {
        throw Exception(
            'Impossible de créer le profil utilisateur: $createError');
      }
    }
  }

  // Gérer les changements d'état d'authentification
  Future<void> _handleAuthStateChange(AuthState data) async {
    final event = data.event;

    if (event == AuthChangeEvent.signedIn && data.session?.user != null) {
      try {
        _currentUser = await _loadOrCreateUserProfile(data.session!.user);
        notifyListeners();
      } catch (e) {
        _setError(e.toString());
      }
    } else if (event == AuthChangeEvent.signedOut) {
      _currentUser = null;
      notifyListeners();
    }
  }

  // Connexion
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      _currentUser = await _authService.signIn(
        email: email,
        password: password,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Inscription (admin uniquement)
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? department,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        role: role,
        department: department,
      );
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Déconnexion
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authService.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Mettre à jour le profil
  Future<bool> updateProfile({
    String? fullName,
    String? department,
  }) async {
    if (_currentUser == null) return false;

    _setLoading(true);
    _setError(null);

    try {
      await _authService.updateProfile(
        userId: _currentUser!.id,
        fullName: fullName,
        department: department,
      );

      // Recharger le profil
      _currentUser = await _authService.getUserProfile(_currentUser!.id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Recharger le profil utilisateur
  Future<void> refreshProfile() async {
    if (_currentUser == null) return;

    _setLoading(true);
    try {
      _currentUser = await _authService.getUserProfile(_currentUser!.id);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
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
