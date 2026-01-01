import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/table_model.dart';

final tableRepositoryProvider = Provider(
  (ref) => TableRepository(Supabase.instance.client),
);

class TableRepository {
  final SupabaseClient _supabase;
  TableRepository(this._supabase);

  Future<String> _getMyRestaurantId() async {
    final userId = _supabase.auth.currentUser!.id;
    final data = await _supabase
        .from('users')
        .select('restaurant_id')
        .eq('id', userId)
        .single();
    return data['restaurant_id'];
  }

  Future<String> _getMyRestaurantSlug(String restaurantId) async {
    final data = await _supabase
        .from('restaurants')
        .select('slug')
        .eq('id', restaurantId)
        .single();
    return data['slug'];
  }

  Stream<List<TableModel>> getTables() async* {
    final restaurantId = await _getMyRestaurantId();

    yield* _supabase
        .from('tables')
        .stream(primaryKey: ['id'])
        .eq('restaurant_id', restaurantId)
        .order('is_active', ascending: false)
        .order('table_number', ascending: true)
        .map((maps) => maps.map((e) => TableModel.fromJson(e)).toList());
  }

  Future<void> addTable(String tableNumber) async {
    final restaurantId = await _getMyRestaurantId();
    final slug = await _getMyRestaurantSlug(restaurantId);

    final res = await _supabase
        .from('tables')
        .insert({'restaurant_id': restaurantId, 'table_number': tableNumber})
        .select()
        .single();

    final tableId = res['id'];

    final qrUrl = 'https://orderinqr.vercel.app/r/$slug/t/$tableId';

    await _supabase.from('tables').update({'qr_url': qrUrl}).eq('id', tableId);
  }

  Future<void> updateTable({
    required String tableId,
    required String tableNumber,
  }) async {
    await _supabase
        .from('tables')
        .update({'table_number': tableNumber})
        .eq('id', tableId);
  }

  Future<void> deleteTable(String tableId) async {
    await _supabase
        .from('tables')
        .update({'is_active': false})
        .eq('id', tableId);
  }

  Future<void> restoreTable(String tableId) async {
    await _supabase
        .from('tables')
        .update({'is_active': true})
        .eq('id', tableId);
  }
}
