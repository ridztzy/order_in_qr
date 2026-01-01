class OrderModel {
  final String id;
  final String restaurantId;
  final String tableNumber;
  final String status;
  final double totalPrice;
  final List<OrderItemModel> items;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.restaurantId,
    required this.tableNumber,
    required this.status,
    required this.totalPrice,
    required this.items,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final tableData = json['tables'];
    final tableNum = tableData != null
        ? tableData['table_number'].toString()
        : '?';

    var listItems = <OrderItemModel>[];
    if (json['order_items'] != null) {
      listItems = (json['order_items'] as List)
          .map((e) => OrderItemModel.fromJson(e))
          .toList();
    }

    return OrderModel(
      id: json['id'],
      restaurantId: json['restaurant_id'],
      tableNumber: tableNum,
      status: json['status'] ?? 'pending_payment',
      totalPrice: (json['total_price'] as num).toDouble(),
      items: listItems,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class OrderItemModel {
  final String id;
  final String menuName;
  final int qty;
  final double price;
  final String? note;

  OrderItemModel({
    required this.id,
    required this.menuName,
    required this.qty,
    required this.price,
    this.note,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    final menuData = json['menus'];
    final name = menuData != null ? menuData['name'] : 'Menu Dihapus';

    return OrderItemModel(
      id: json['id'],
      menuName: name,
      qty: json['qty'] ?? 1,
      price: (json['price_at_time'] as num).toDouble(),
      note: json['note'],
    );
  }
}
