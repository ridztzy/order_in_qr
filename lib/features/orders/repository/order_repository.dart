import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';

final orderRepositoryProvider = Provider(
  (ref) => OrderRepository(Supabase.instance.client),
);

class OrderRepository {
  final SupabaseClient _supabase;
  OrderRepository(this._supabase);

  Future<String> _getMyRestaurantId() async {
    final userId = _supabase.auth.currentUser!.id;
    final data = await _supabase
        .from('users')
        .select('restaurant_id')
        .eq('id', userId)
        .single();
    return data['restaurant_id'];
  }

  Stream<List<OrderModel>> getOrders() async* {
    final restaurantId = await _getMyRestaurantId();

    yield* _supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('restaurant_id', restaurantId)
        .order('created_at', ascending: true)
        .asyncMap((data) async {
          final fullData = await _supabase
              .from('orders')
              .select('*, tables(table_number), order_items(*, menus(name))')
              .eq('restaurant_id', restaurantId)
              .order('created_at', ascending: false);

          return (fullData as List).map((e) => OrderModel.fromJson(e)).toList();
        });
  }

  Future<void> updateStatus(String orderId, String newStatus) async {
    await _supabase
        .from('orders')
        .update({'status': newStatus})
        .eq('id', orderId);
  }

  Future<void> payOrder({
    required String orderId,
    required String method,
    required double amount,
  }) async {
    await _supabase.rpc(
      'process_payment',
      params: {'p_order_id': orderId, 'p_method': method, 'p_amount': amount},
    );
  }

  Future<void> confirmCashPaymentByToken({
    required String token,
    required String method,
    required double amount,
  }) async {
    await _supabase.rpc(
      'confirm_cash_payment',
      params: {'p_token': token, 'p_method': method, 'p_amount': amount},
    );
  }

  Future<Map<String, dynamic>?> resolvePaymentToken(String token) async {
    final res = await _supabase.rpc(
      'resolve_payment_token',
      params: {'p_token': token},
    );

    if (res is List && res.isNotEmpty) {
      return Map<String, dynamic>.from(res.first as Map);
    }
    return null;
  }
}
