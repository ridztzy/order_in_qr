class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
  });
}

class OrderLite {
  final String id;
  final String? orderNumber;
  final double totalPrice;
  final DateTime createdAt;

  const OrderLite({
    required this.id,
    required this.orderNumber,
    required this.totalPrice,
    required this.createdAt,
  });

  factory OrderLite.fromMap(Map<String, dynamic> map) {
    return OrderLite(
      id: map['id']?.toString() ?? '',
      orderNumber: map['order_number']?.toString(),
      totalPrice: (map['total_price'] as num?)?.toDouble() ?? 0,
      createdAt:
          DateTime.tryParse(map['created_at']?.toString() ?? '') ??
              DateTime.now(),
    );
  }
}
