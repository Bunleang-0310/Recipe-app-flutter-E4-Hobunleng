class Category {
  final String id;
  final String name;
  final String? thumbnail;
  final String? description;

  Category({
    required this.id,
    required this.name,
    this.thumbnail,
    this.description,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['idCategory']?.toString() ?? json['id']?.toString() ?? '',
      name: json['strCategory'] ?? json['category'] ?? json['name'] ?? '',
      thumbnail:
          json['strCategoryThumb'] ??
          json['categoryThumb'] ??
          json['thumbnail'],
      description:
          json['strCategoryDescription'] ??
          json['categoryDescription'] ??
          json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idCategory': id,
      'strCategory': name,
      'strCategoryThumb': thumbnail,
      'strCategoryDescription': description,
    };
  }
}
