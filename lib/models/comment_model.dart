class CommentAuthor {
  final String id;
  final String username;
  final String avatar;

  const CommentAuthor({required this.id, required this.username, this.avatar = ''});

  String get avatarUrl {
    if (avatar.isEmpty) return '';
    if (avatar.startsWith('http')) return avatar;
    return 'http://localhost:3000$avatar';
  }

  factory CommentAuthor.fromJson(Map<String, dynamic> json) {
    return CommentAuthor(
      id: json['_id'] ?? json['id'] ?? '',
      username: json['username'] ?? 'Anonymous',
      avatar: json['avatar'] ?? '',
    );
  }
}

class CommentModel {
  final String id;
  final String content;
  final CommentAuthor author;
  final String? articleId;
  final String? postId;
  final String? parentId;
  final bool isApproved;
  final int likesCount;
  final DateTime? createdAt;

  const CommentModel({
    required this.id,
    required this.content,
    required this.author,
    this.articleId,
    this.postId,
    this.parentId,
    this.isApproved = true,
    this.likesCount = 0,
    this.createdAt,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['_id'] ?? json['id'] ?? '',
      content: json['content'] ?? '',
      author: json['author'] is Map
          ? CommentAuthor.fromJson(json['author'])
          : CommentAuthor(id: '', username: 'Anonymous'),
      articleId: json['article'],
      postId: json['post'],
      parentId: json['parent'],
      isApproved: json['isApproved'] ?? true,
      likesCount: json['likesCount'] ?? 0,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }
}
