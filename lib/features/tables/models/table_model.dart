class TableModel {
  final String id;
  final String restaurantId;
  final String tableNumber;
  final String? qrUrl;
  final bool isActive;

  TableModel({
    required this.id,
    required this.restaurantId,
    required this.tableNumber,
    this.qrUrl,
    required this.isActive,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
      id: json['id'] ?? '',
      restaurantId: json['restaurant_id'] ?? '',
      tableNumber: json['table_number']?.toString() ?? '',
      qrUrl: json['qr_url'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'restaurant_id': restaurantId,
      'table_number': tableNumber,
      'qr_url': qrUrl,
      'is_active': isActive,
    };
  }
}
