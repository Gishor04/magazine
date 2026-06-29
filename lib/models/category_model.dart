class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String color;
  final String icon;
  final String image;
  final bool isActive;
  final int order;
  final int articleCount;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description = '',
    this.color = '#4F46E5',
    this.icon = 'article',
    this.image = '',
    this.isActive = true,
    this.order = 0,
    this.articleCount = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      color: json['color'] ?? '#4F46E5',
      icon: json['icon'] ?? 'article',
      image: json['image'] ?? '',
      isActive: json['isActive'] ?? true,
      order: json['order'] ?? 0,
      articleCount: json['articleCount'] ?? 0,
    );
  }
}
