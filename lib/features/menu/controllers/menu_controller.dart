import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/menu_model.dart';
import '../repository/menu_repository.dart';
import 'dart:io';
import 'package:flutter/material.dart';

part 'menu_controller.g.dart';

@riverpod
Stream<List<MenuModel>> menuStream(Ref ref) async* {
  final repository = ref.watch(menuRepositoryProvider);
  yield* repository.getMenus();
}

@Riverpod(keepAlive: true)
class MenuController extends _$MenuController {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  Future<void> addMenu({
    required String name,
    required String price,
    required String description,
    String? category, 
    required bool isAvailable,
    File? image,
    required BuildContext context,
  }) async {
    
    final priceDouble = double.tryParse(price);
    if (priceDouble == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Masukkan harga yang valid'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    state = const AsyncValue.loading(); 

    final repository = ref.read(menuRepositoryProvider);

    final res = await AsyncValue.guard(
      () => repository.addMenu(
        name: name,
        price: priceDouble,
        description: description,
        category: category,
        isAvailable: isAvailable,
        imageFile: image,
      ),
    );

    if (!ref.mounted) return;
    state = res;

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${res.error}'),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Menu berhasil ditambahkan!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); 
      }
    }
  }

  Future<void> updateMenu({
    required String menuId,
    required String name,
    required String price,
    required String description,
    String? category,
    required bool isAvailable,
    required String? existingImageUrl,
    File? image,
    required BuildContext context,
  }) async {
    final priceDouble = double.tryParse(price);
    if (priceDouble == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Masukkan harga yang valid'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    state = const AsyncValue.loading();
    final repository = ref.read(menuRepositoryProvider);

    final res = await AsyncValue.guard(
      () => repository.updateMenu(
        menuId: menuId,
        name: name,
        price: priceDouble,
        description: description,
        category: category,
        isAvailable: isAvailable,
        existingImageUrl: existingImageUrl,
        imageFile: image,
      ),
    );

    if (!ref.mounted) return;
    state = res;

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${res.error}'),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Menu berhasil diperbarui!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> deleteMenu({
    required String menuId,
    required BuildContext context,
  }) async {
    state = const AsyncValue.loading();
    final repository = ref.read(menuRepositoryProvider);

    final res = await AsyncValue.guard(
      () => repository.deleteMenu(menuId),
    );

    if (!ref.mounted) return;
    state = res;

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${res.error}'),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Menu dinonaktifkan.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> restoreMenu({
    required String menuId,
    required BuildContext context,
  }) async {
    state = const AsyncValue.loading();
    final repository = ref.read(menuRepositoryProvider);

    final res = await AsyncValue.guard(
      () => repository.restoreMenu(menuId),
    );

    if (!ref.mounted) return;
    state = res;

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${res.error}'),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Menu berhasil dipulihkan!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> deleteMenuPermanently({
    required String menuId,
    required BuildContext context,
  }) async {
    state = const AsyncValue.loading();
    final repository = ref.read(menuRepositoryProvider);

    final res = await AsyncValue.guard(
      () => repository.deleteMenuPermanently(menuId),
    );

    if (!ref.mounted) return;
    state = res;

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${res.error}'),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Menu dihapus permanen.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
}
