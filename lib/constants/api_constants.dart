class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api',
  );

  // Auth
  static const String register = '$baseUrl/auth/register';
  static const String login = '$baseUrl/auth/login';
  static const String me = '$baseUrl/auth/me';
  static const String updateProfile = '$baseUrl/auth/me';
  static const String uploadAvatar = '$baseUrl/auth/avatar';
  static const String changePassword = '$baseUrl/auth/change-password';
  static const String forgotPassword = '$baseUrl/auth/forgot-password';
  static const String resetPassword = '$baseUrl/auth/reset-password';
  static const String newsletter = '$baseUrl/auth/newsletter';

  // Articles
  static const String articles = '$baseUrl/articles';
  static const String featuredArticles = '$baseUrl/articles/featured';
  static const String trendingArticles = '$baseUrl/articles/trending';
  static const String breakingNews = '$baseUrl/articles/breaking';

  // Posts
  static const String posts = '$baseUrl/posts';
  static const String myPosts = '$baseUrl/posts/my';

  // Categories
  static const String categories = '$baseUrl/categories';

  // Contact
  static const String contact = '$baseUrl/contact';

  // Notifications
  static const String notifications = '$baseUrl/notifications';
  static const String readAllNotifications = '$baseUrl/notifications/read-all';

  // Media
  static const String mediaUpload = '$baseUrl/media/upload';

  // User
  static const String bookmarks = '$baseUrl/users/bookmarks';
  static const String readingHistory = '$baseUrl/users/reading-history';
  static const String recommended = '$baseUrl/users/recommended';

  // Admin
  static const String adminDashboard = '$baseUrl/admin/dashboard';
  static const String adminUsers = '$baseUrl/admin/users';
  static const String adminArticles = '$baseUrl/admin/articles';
  static const String adminPosts = '$baseUrl/admin/posts';
  static const String adminComments = '$baseUrl/admin/comments';
  static const String adminMessages = '$baseUrl/admin/messages';
  static const String adminAnalytics = '$baseUrl/admin/analytics';
  static const String adminSettings = '$baseUrl/admin/settings';
  static const String broadcastNotification = '$baseUrl/notifications/broadcast';

  // Static uploads base
  static const String uploadsBase = 'http://localhost:3000';
}
