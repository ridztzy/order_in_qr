import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final SupabaseClient _supabase;
  NotificationRepository(this._supabase);

  Stream<List<OrderLite>> watchOrdersLite() async* {
    final restaurantId = await _getMyRestaurantId();
    yield* _supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('restaurant_id', restaurantId)
        .order('created_at', ascending: false)
        .map(
          (rows) => rows
              .map((row) => OrderLite.fromMap(row as Map<String, dynamic>))
              .toList(),
        );
  }

  Future<String> _getMyRestaurantId() async {
    final userId = _supabase.auth.currentUser!.id;
    final data = await _supabase
        .from('users')
        .select('restaurant_id')
        .eq('id', userId)
        .single();
    return data['restaurant_id'];
  }
}
