import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repository/auth_repository.dart';
import '../../../core/utils/show_snackbar.dart';

part 'auth_controller.g.dart'; 


@riverpod
class AuthController extends _$AuthController {
  
  
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  
  Future<void> login({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    state = const AsyncValue.loading(); 
    
    
    final repository = ref.read(authRepositoryProvider);

    
    final res = await AsyncValue.guard(() => repository.login(
          email: email, 
          password: password
        ));
    
    state = res; 

    if (res.hasError) {
      if (context.mounted) { 
        showSnackBar(context, res.error.toString(), isError: true);
      }
    } 
    
  }

  
  Future<void> register({
    required String email,
    required String password,
    required String ownerName,
    required String restaurantName,
    required BuildContext context,
  }) async {
    state = const AsyncValue.loading();
    
    final repository = ref.read(authRepositoryProvider);

    final res = await AsyncValue.guard(() => repository.register(
          email: email,
          password: password,
          ownerName: ownerName,
          restaurantName: restaurantName,
        ));

    state = res;

    if (context.mounted) {
      if (res.hasError) {
        showSnackBar(context, 'Gagal Daftar: ${res.error}', isError: true);
      } else {
        showSnackBar(context, 'Berhasil mendaftar! Silakan login.');
        Navigator.pop(context); 
      }
    }
  }

  
  Future<void> logout(BuildContext context) async {
    final repository = ref.read(authRepositoryProvider);
    
    final res = await AsyncValue.guard(() => repository.logout());
    
    if (res.hasError && context.mounted) {
      showSnackBar(context, res.error.toString(), isError: true);
    }
  }
}