import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/table_model.dart';
import '../repository/table_repository.dart';

part 'table_controller.g.dart';

@riverpod
Stream<List<TableModel>> tableStream(Ref ref) async* {
  final repository = ref.read(tableRepositoryProvider);
  yield* repository.getTables();
}

@riverpod
class TableController extends _$TableController {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<void> addTable(String number, BuildContext context) async {
    state = const AsyncValue.loading();
    final repository = ref.read(tableRepositoryProvider);

    final res = await AsyncValue.guard(() => repository.addTable(number));

    state = res;

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${res.error}')));
      } else {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Meja berhasil dibuat!')));
      }
    }
  }

  Future<void> updateTable({
    required String tableId,
    required String number,
    required BuildContext context,
  }) async {
    state = const AsyncValue.loading();
    final repository = ref.read(tableRepositoryProvider);

    final res = await AsyncValue.guard(
      () => repository.updateTable(tableId: tableId, tableNumber: number),
    );

    state = res;

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${res.error}')));
      } else {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Meja berhasil diperbarui!')),
        );
      }
    }
  }

  Future<void> deleteTable({
    required String tableId,
    required BuildContext context,
  }) async {
    state = const AsyncValue.loading();
    final repository = ref.read(tableRepositoryProvider);

    final res = await AsyncValue.guard(() => repository.deleteTable(tableId));

    state = res;

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${res.error}')));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Meja dinonaktifkan.')));
      }
    }
  }

  Future<void> restoreTable({
    required String tableId,
    required BuildContext context,
  }) async {
    state = const AsyncValue.loading();
    final repository = ref.read(tableRepositoryProvider);

    final res = await AsyncValue.guard(() => repository.restoreTable(tableId));

    state = res;

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${res.error}')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Meja berhasil dipulihkan!')),
        );
      }
    }
  }
}
