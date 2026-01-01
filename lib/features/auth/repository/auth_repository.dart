import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(Supabase.instance.client),
);

class AuthRepository {
  final SupabaseClient _supabase;

  AuthRepository(this._supabase);

  Session? get currentSession => _supabase.auth.currentSession;

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> register({
    required String email,
    required String password,
    required String ownerName,
    required String restaurantName,
  }) async {
    final authResponse = await _supabase.auth.signUp(
      email: email,
      password: password,
    );

    if (authResponse.user == null) throw 'Gagal membuat akun auth';

    if (authResponse.session == null) {
      throw 'Registrasi berhasil! Namun silakan cek email untuk verifikasi akun sebelum bisa membuat restoran.';
    }

    final userId = authResponse.user!.id;

    final slug =
        '${restaurantName.toLowerCase().replaceAll(RegExp(r'\s+'), '-')}-${DateTime.now().millisecondsSinceEpoch}';

    final restoData = await _supabase
        .from('restaurants')
        .insert({'name': restaurantName, 'slug': slug, 'plan': 'free'})
        .select()
        .single();

    final restaurantId = restoData['id'];

    await _supabase.from('users').insert({
      'id': userId,
      'restaurant_id': restaurantId,
      'name': ownerName,
      'role': 'owner',
    });
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }
}
