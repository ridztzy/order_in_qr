import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/utils/formatters.dart';
import '../models/notification_model.dart';
import '../repository/notification_repository.dart';

final notificationRepositoryProvider = Provider(
  (ref) => NotificationRepository(Supabase.instance.client),
);

final orderNotificationsStreamProvider =
    StreamProvider<List<OrderLite>>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  return repository.watchOrdersLite();
});

final notificationsControllerProvider =
    NotifierProvider<NotificationsController, List<AppNotification>>(
  NotificationsController.new,
);

class NotificationsController extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => const [];

  final Set<String> _seenOrderIds = {};
  bool _initialized = false;

  List<AppNotification> ingestOrders(List<OrderLite> orders) {
    if (!_initialized) {
      for (final order in orders) {
        _seenOrderIds.add(order.id);
      }
      _initialized = true;
      return const [];
    }

    final List<AppNotification> newItems = [];
    for (final order in orders) {
      if (_seenOrderIds.add(order.id)) {
        final label = order.orderNumber != null && order.orderNumber!.isNotEmpty
            ? 'Order #${order.orderNumber}'
            : order.id.substring(0, 6);
        final totalLabel = Formatters.formatRupiah(order.totalPrice);
        final timeLabel = Formatters.formatDateShort(order.createdAt);
        newItems.add(
          AppNotification(
            id: order.id,
            title: "Order masuk",
            message: "$label • $totalLabel • $timeLabel",
            createdAt: order.createdAt,
          ),
        );
      }
    }

    if (newItems.isEmpty) return const [];

    state = [...newItems, ...state].take(50).toList();
    return newItems;
  }

  void clearAll() {
    state = const [];
  }
}
