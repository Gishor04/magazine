class UserModel {
  final String id;
  final String username;
  final String email;
  final String role;
  final String avatar;
  final String bio;
  final String phone;
  final String website;
  final String location;
  final String status;
  final bool isNewsletterSubscribed;
  final List<String> interests;
  final Map<String, dynamic> socialLinks;
  final Map<String, dynamic> notificationSettings;
  final DateTime? createdAt;
  final DateTime? lastLogin;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.role = 'member',
    this.avatar = '',
    this.bio = '',
    this.phone = '',
    this.website = '',
    this.location = '',
    this.status = 'active',
    this.isNewsletterSubscribed = false,
    this.interests = const [],
    this.socialLinks = const {},
    this.notificationSettings = const {},
    this.createdAt,
    this.lastLogin,
  });

  bool get isAdmin => role == 'admin';
  bool get isActive => status == 'active';

  String get avatarUrl {
    if (avatar.isEmpty) return '';
    if (avatar.startsWith('http')) return avatar;
    return 'http://localhost:3000$avatar';
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'member',
      avatar: json['avatar'] ?? '',
      bio: json['bio'] ?? '',
      phone: json['phone'] ?? '',
      website: json['website'] ?? '',
      location: json['location'] ?? '',
      status: json['status'] ?? 'active',
      isNewsletterSubscribed: json['isNewsletterSubscribed'] ?? false,
      interests: List<String>.from(json['interests'] ?? []),
      socialLinks: Map<String, dynamic>.from(json['socialLinks'] ?? {}),
      notificationSettings: Map<String, dynamic>.from(json['notificationSettings'] ?? {}),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      lastLogin: json['lastLogin'] != null ? DateTime.tryParse(json['lastLogin']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'email': email,
    'role': role,
    'avatar': avatar,
    'bio': bio,
    'phone': phone,
    'website': website,
    'location': location,
    'status': status,
    'isNewsletterSubscribed': isNewsletterSubscribed,
    'interests': interests,
    'socialLinks': socialLinks,
    'notificationSettings': notificationSettings,
  };

  UserModel copyWith({
    String? id,
    String? username,
    String? email,
    String? role,
    String? avatar,
    String? bio,
    String? phone,
    String? website,
    String? location,
    String? status,
    bool? isNewsletterSubscribed,
    List<String>? interests,
    Map<String, dynamic>? socialLinks,
    Map<String, dynamic>? notificationSettings,
    DateTime? createdAt,
    DateTime? lastLogin,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      role: role ?? this.role,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      location: location ?? this.location,
      status: status ?? this.status,
      isNewsletterSubscribed: isNewsletterSubscribed ?? this.isNewsletterSubscribed,
      interests: interests ?? this.interests,
      socialLinks: socialLinks ?? this.socialLinks,
      notificationSettings: notificationSettings ?? this.notificationSettings,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }
}
