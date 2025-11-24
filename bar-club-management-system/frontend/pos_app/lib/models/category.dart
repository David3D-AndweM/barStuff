class Category {
  final int id;
  final String name;
  final String? description;
  final int? parentId;
  final String? parentName;
  final bool isActive;
  final List<Category>? subcategories;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.parentId,
    this.parentName,
    required this.isActive,
    this.subcategories,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      parentId: json['parent'],
      parentName: json['parent_name'],
      isActive: json['is_active'] ?? true,
      subcategories: json['subcategories'] != null
          ? (json['subcategories'] as List)
              .map((cat) => Category.fromJson(cat))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'parent': parentId,
      'is_active': isActive,
    };
  }
}
