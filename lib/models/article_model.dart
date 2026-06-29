class ArticleModel {
  final String id;
  final String title;
  final String slug;
  final String description;
  final String content;
  final String featuredImage;
  final String authorName;
  final String categoryName;
  final String categorySlug;
  final List<String> tags;
  final String status;
  final bool isFeatured;
  final bool isTrending;
  final bool isBreaking;
  final int views;
  final int readTime;
  final int likesCount;
  final int commentsCount;
  final int bookmarksCount;
  final DateTime? publishedAt;
  final DateTime? createdAt;

  const ArticleModel({
    required this.id,
    required this.title,
    this.slug = '',
    required this.description,
    this.content = '',
    this.featuredImage = '',
    this.authorName = 'Editorial Team',
    this.categoryName = '',
    this.categorySlug = '',
    this.tags = const [],
    this.status = 'published',
    this.isFeatured = false,
    this.isTrending = false,
    this.isBreaking = false,
    this.views = 0,
    this.readTime = 5,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.bookmarksCount = 0,
    this.publishedAt,
    this.createdAt,
  });

  String get imageUrl {
    if (featuredImage.isEmpty) return '';
    if (featuredImage.startsWith('http')) return featuredImage;
    return 'http://localhost:3000$featuredImage';
  }

  DateTime get displayDate => publishedAt ?? createdAt ?? DateTime.now();

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      content: json['content'] ?? '',
      featuredImage: json['featuredImage'] ?? json['image'] ?? '',
      authorName: json['authorName'] ?? 'Editorial Team',
      categoryName: json['categoryName'] ?? json['category'] ?? '',
      categorySlug: json['categorySlug'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      status: json['status'] ?? 'published',
      isFeatured: json['isFeatured'] ?? false,
      isTrending: json['isTrending'] ?? false,
      isBreaking: json['isBreaking'] ?? false,
      views: json['views'] ?? 0,
      readTime: json['readTime'] ?? 5,
      likesCount: json['likesCount'] ?? 0,
      commentsCount: json['commentsCount'] ?? 0,
      bookmarksCount: json['bookmarksCount'] ?? 0,
      publishedAt: json['publishedAt'] != null ? DateTime.tryParse(json['publishedAt']) : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }
}
