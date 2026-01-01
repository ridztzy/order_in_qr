class ProfileModel {
  final String name;
  final String email;
  final String role;
  final String restaurantName;
  final String restaurantSlug;

  ProfileModel({
    required this.name,
    required this.email,
    required this.role,
    required this.restaurantName,
    required this.restaurantSlug,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> userMap, Map<String, dynamic> restoMap, String email) {
    return ProfileModel(
      name: userMap['name'] ?? 'Tanpa Nama',
      email: email,
      role: userMap['role'] ?? 'cashier',
      restaurantName: restoMap['name'] ?? 'Resto',
      restaurantSlug: restoMap['slug'] ?? '',
    );
  }
}