import '../models/requester_model.dart';
import 'supabase_service.dart';

class RequesterService {
  final _supabase = SupabaseService.instance;

  // Récupérer tous les demandeurs
  Future<List<RequesterModel>> getAllRequesters() async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client
            .from('requesters')
            .select()
            .order('name', ascending: true);

        return (response as List)
            .map((item) => RequesterModel.fromJson(item))
            .toList();
      },
      errorMessage: 'Impossible de récupérer les demandeurs',
    );
  }

  // Rechercher des demandeurs par nom
  Future<List<RequesterModel>> searchRequesters(String query) async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client
            .from('requesters')
            .select()
            .ilike('name', '%$query%')
            .order('name', ascending: true)
            .limit(10);

        return (response as List)
            .map((item) => RequesterModel.fromJson(item))
            .toList();
      },
      errorMessage: 'Impossible de rechercher les demandeurs',
    );
  }

  // Créer un nouveau demandeur
  Future<RequesterModel> createRequester(String name) async {
    return _supabase.handleSupabaseCall(
      () async {
        final response = await _supabase.client
            .from('requesters')
            .insert({'name': name.trim()})
            .select()
            .single();

        return RequesterModel.fromJson(response);
      },
      errorMessage: 'Impossible de créer le demandeur',
    );
  }

  // Créer ou récupérer un demandeur existant
  Future<RequesterModel> getOrCreateRequester(String name) async {
    return _supabase.handleSupabaseCall(
      () async {
        // Chercher d'abord si le nom existe déjà (insensible à la casse)
        final existing = await _supabase.client
            .from('requesters')
            .select()
            .ilike('name', name.trim())
            .maybeSingle();

        if (existing != null) {
          return RequesterModel.fromJson(existing);
        }

        // Sinon, créer un nouveau demandeur
        final response = await _supabase.client
            .from('requesters')
            .insert({'name': name.trim()})
            .select()
            .single();

        return RequesterModel.fromJson(response);
      },
      errorMessage: 'Impossible de créer/récupérer le demandeur',
    );
  }

  // Supprimer un demandeur
  Future<void> deleteRequester(String id) async {
    return _supabase.handleSupabaseCall(
      () async {
        await _supabase.client
            .from('requesters')
            .delete()
            .eq('id', id);
      },
      errorMessage: 'Impossible de supprimer le demandeur',
    );
  }
}