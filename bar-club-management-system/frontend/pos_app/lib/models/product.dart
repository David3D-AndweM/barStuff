class Product {
  final int id;
  final String name;
  final String description;
  final int categoryId;
  final String categoryName;
  final String category;
  final double price;
  final String? barcode;
  final bool isActive;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    required this.price,
    this.barcode,
    required this.isActive,
  }) : category = categoryName;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      categoryId: json['category'],
      categoryName: json['category_name'] ?? '',
      price: double.parse(json['price'].toString()),
      barcode: json['barcode'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': categoryId,
      'category_name': categoryName,
      'price': price,
      'barcode': barcode,
      'is_active': isActive,
    };
  }
}
