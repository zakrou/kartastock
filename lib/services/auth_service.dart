import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'supabase_service.dart';

class AuthService {
  final _supabase = SupabaseService.instance;

  User? get currentUser => _supabase.client.auth.currentUser;

  Stream<AuthState> get authStateChanges =>
      _supabase.client.auth.onAuthStateChange;

  // Connexion
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client.auth.signInWithPassword(
          email: email,
          password: password,
        );

        if (response.user == null) {
          debugPrint(
              'Erreur lors de la connexion: Utilisateur non trouvé après signInWithPassword.');
          throw Exception('Échec de la connexion');
        }

        return await getUserProfile(response.user!.id);
      },
      errorMessage: 'Échec de la connexion. Vérifiez vos identifiants.',
    );
  }

  // Inscription (pour admin seulement)
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? department,
  }) async {
    return _supabase.handleSupabaseCall(
      () async {
        debugPrint('📝 Inscription de: $email');

        // Créer l'utilisateur avec les métadonnées
        final response = await _supabase.client.auth.signUp(
          email: email,
          password: password,
          data: {
            'full_name': fullName,
            'role': role,
            'department': department,
          },
        );

        if (response.user == null) {
          debugPrint(
              'Erreur lors de l\'inscription: Utilisateur non créé après signUp.');
          throw Exception('Échec de l\'inscription');
        }

        debugPrint('✅ Utilisateur créé dans auth: ${response.user!.id}');

        // Attendre un peu pour laisser les triggers s'exécuter
        await Future.delayed(const Duration(milliseconds: 500));

        // Vérifier si le profil a été créé par le trigger
        try {
          debugPrint('📋 Vérification du profil...');
          return await getUserProfile(response.user!.id);
        } catch (e) {
          debugPrint('⚠️ Profil non trouvé, création manuelle...');
          debugPrint(
              'Erreur lors de la création du profil: $e'); // Added based on instruction

          // Si le trigger a échoué, créer manuellement
          await _supabase.client.from('users').insert({
            'id': response.user!.id,
            'email': email,
            'full_name': fullName,
            'role': role,
            'department': department,
            'created_at': DateTime.now().toIso8601String(),
          });

          debugPrint('✅ Profil créé manuellement'); // Replaced print
          debugPrint(
              'Profil créé avec succès: ${response.user}'); // Added based on instruction
          return await getUserProfile(response.user!.id);
        }
      },
      errorMessage: 'Échec de l\'inscription',
    );
  }

  // Récupérer le profil utilisateur
  Future<UserModel> getUserProfile(String userId) async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client
            .from('users')
            .select()
            .eq('id', userId)
            .single();

        return UserModel.fromJson(
            response); // 'const' removed as it's a factory constructor
      },
      errorMessage: 'Impossible de récupérer le profil utilisateur',
    );
  }

  // Déconnexion
  Future<void> signOut() async {
    return _supabase.handleSupabaseCall(
      () => _supabase.client.auth.signOut(),
      errorMessage: 'Échec de la déconnexion',
    );
  }

  // Récupérer tous les utilisateurs (admin uniquement)
  Future<List<UserModel>> getAllUsers() async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client
            .from('users')
            .select()
            .order('created_at', ascending: false);

        return (response as List)
            .map((user) => UserModel.fromJson(user))
            .toList();
      },
      errorMessage: 'Impossible de récupérer les utilisateurs',
    );
  }

  // Mettre à jour le profil
  Future<void> updateProfile({
    required String userId,
    String? fullName,
    String? department,
  }) async {
    return _supabase.handleSupabaseCall(
      () async {
        final updates = <String, dynamic>{
          'updated_at': DateTime.now().toIso8601String(),
        };

        if (fullName != null) updates['full_name'] = fullName;
        if (department != null) updates['department'] = department;

        await _supabase.client.from('users').update(updates).eq('id', userId);
      },
      errorMessage: 'Impossible de mettre à jour le profil',
    );
  }
}
