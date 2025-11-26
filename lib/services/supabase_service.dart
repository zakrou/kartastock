import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance {
    _instance ??= SupabaseService._();
    return _instance!;
  }

  SupabaseService._();

  SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }

  // Helper pour gérer les erreurs
  Future<T> handleSupabaseCall<T>(
    Future<T> Function() call, {
    String? errorMessage,
  }) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw Exception(errorMessage ?? e.message);
    } on AuthException catch (e) {
      throw Exception(errorMessage ?? e.message);
    } catch (e) {
      throw Exception(errorMessage ?? 'Une erreur est survenue: $e');
    }
  }
}
