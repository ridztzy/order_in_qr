import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/menu_model.dart';
import 'dart:io';

final menuRepositoryProvider = Provider(
  (ref) => MenuRepository(Supabase.instance.client),
);

class MenuRepository {
  final SupabaseClient _supabase;
  MenuRepository(this._supabase);

  Future<String?> _getMyRestaurantId() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User belum login');

    final data = await _supabase
        .from('users')
        .select('restaurant_id')
        .eq('id', userId)
        .maybeSingle();

    final restaurantId = data == null ? null : data['restaurant_id'] as String?;
    return restaurantId;
  }

  Future<String?> uploadImage(File imageFile) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = 'menus/$fileName';

      await _supabase.storage
          .from('menu_images')
          .upload(
            path,
            imageFile,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );

      final imageUrl = _supabase.storage.from('menu_images').getPublicUrl(path);
      return imageUrl;
    } catch (e) {
      throw Exception('Gagal upload gambar: $e');
    }
  }

  Future<void> addMenu({
    required String name,
    required double price,
    required String description,
    String? category,
    required bool isAvailable,
    required File? imageFile,
  }) async {
    final restaurantId = await _getMyRestaurantId();
    if (restaurantId == null) throw Exception("Restoran tidak ditemukan");

    String? imageUrl;

    if (imageFile != null) {
      imageUrl = await uploadImage(imageFile);
    }

    await _supabase.from('menus').insert({
      'restaurant_id': restaurantId,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'image_url': imageUrl,
      'is_available': isAvailable,
      'is_active': true,
    });
  }

  Stream<List<MenuModel>> getMenus() async* {
    final restaurantId = await _getMyRestaurantId();
    if (restaurantId == null) {
      yield [];
      return;
    }

    yield* _supabase
        .from('menus')
        .stream(primaryKey: ['id'])
        .eq('restaurant_id', restaurantId)
        .order('is_active', ascending: false)
        .order('name', ascending: true)
        .map((maps) => maps.map((e) => MenuModel.fromJson(e)).toList());
  }

  Future<void> updateMenu({
    required String menuId,
    required String name,
    required double price,
    required String description,
    String? category,
    required bool isAvailable,
    required String? existingImageUrl,
    required File? imageFile,
  }) async {
    String? imageUrl = existingImageUrl;
    if (imageFile != null) {
      imageUrl = await uploadImage(imageFile);
    }

    await _supabase
        .from('menus')
        .update({
          'name': name,
          'description': description,
          'category': category,
          'price': price,
          'image_url': imageUrl,
          'is_available': isAvailable,
        })
        .eq('id', menuId);
  }

  Future<void> deleteMenu(String menuId) async {
    await _supabase.from('menus').update({'is_active': false}).eq('id', menuId);
  }

  Future<void> restoreMenu(String menuId) async {
    await _supabase.from('menus').update({'is_active': true}).eq('id', menuId);
  }

  Future<void> deleteMenuPermanently(String menuId) async {
    await _supabase.from('menus').delete().eq('id', menuId);
  }
}
