import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/order_model.dart';
import '../repository/order_repository.dart';

part 'order_controller.g.dart';

@riverpod
Stream<List<OrderModel>> orderStream(Ref ref) async* {
  final repository = ref.watch(orderRepositoryProvider);
  yield* repository.getOrders();
}

@riverpod
class OrderController extends _$OrderController {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<void> processPayment(
    String orderId,
    String method,
    double amount,
    BuildContext context,
  ) async {
    state = const AsyncValue.loading();
    final repository = ref.read(orderRepositoryProvider);

    final res = await AsyncValue.guard(
      () =>
          repository.payOrder(orderId: orderId, method: method, amount: amount),
    );

    if (ref.mounted) state = res;

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pembayaran gagal: ${res.error}')),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Pembayaran Berhasil! ✅')));
        Navigator.pop(context);
      }
    }
  }

  Future<void> updateStatus(
    String orderId,
    String newStatus,
    BuildContext context,
  ) async {
    state = const AsyncValue.loading();
    final repository = ref.read(orderRepositoryProvider);

    final res = await AsyncValue.guard(
      () => repository.updateStatus(orderId, newStatus),
    );

    if (ref.mounted) {
      state = res;
    }

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal update: ${res.error}')));
      }
    }
  }

  Future<void> confirmCashPaymentToken(
    String token,
    String method,
    double amount,
    BuildContext context,
  ) async {
    state = const AsyncValue.loading();
    final repository = ref.read(orderRepositoryProvider);

    final res = await AsyncValue.guard(
      () => repository.confirmCashPaymentByToken(
        token: token,
        method: method,
        amount: amount,
      ),
    );

    if (ref.mounted) state = res;

    if (context.mounted) {
      if (res.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Konfirmasi gagal: ${res.error}')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pembayaran dikonfirmasi ✅')),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<Map<String, dynamic>?> resolveToken(
    String token,
    BuildContext context,
  ) async {
    final repo = ref.read(orderRepositoryProvider);

    try {
      final data = await repo.resolvePaymentToken(token);
      if (data == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Token tidak valid / expired / sudah dipakai'),
          ),
        );
      }
      return data;
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal resolve token: $e')));
      return null;
    }
  }
}
