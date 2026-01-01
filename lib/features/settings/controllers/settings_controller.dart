import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/profile_model.dart';
import '../../auth/controllers/auth_controller.dart';

part 'settings_controller.g.dart';

class SettingsRepository {
  final SupabaseClient _supabase;
  SettingsRepository(this._supabase);

  Future<ProfileModel> getProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception("User tidak login");

    final data = await _supabase
        .from('users')
        .select('*, restaurants(*)')
        .eq('id', user.id)
        .single();

    final restoData = data['restaurants'] as Map<String, dynamic>;

    return ProfileModel.fromMap(data, restoData, user.email ?? '');
  }
}

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(Supabase.instance.client),
);

@riverpod
Future<ProfileModel> userProfile(Ref ref) async {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.getProfile();
}
