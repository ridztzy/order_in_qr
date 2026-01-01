class MenuModel {
  final String id;
  final String restaurantId;
  final String name;
  final String? description;
  final String? category;
  final double price;
  final String? imageUrl;
  final bool isAvailable;
  final bool isActive;

  MenuModel({
    required this.id,
    required this.restaurantId,
    required this.name,
    this.description,
    this.category,
    required this.price,
    this.imageUrl,
    required this.isAvailable,
    required this.isActive,
  });

  factory MenuModel.fromJson(Map<String, dynamic> json) {
    return MenuModel(
      id: json['id'] ?? '',
      restaurantId: json['restaurant_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      category: json['category'] as String?,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'],
      isAvailable: json['is_available'] ?? true,
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'restaurant_id': restaurantId,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'image_url': imageUrl,
      'is_available': isAvailable,
      'is_active': isActive,
    };
  }
}
