import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'auth_services.dart';

class NewsService {
  static String get _baseUrl =>
      kIsWeb ? 'http://localhost:3000/api' : 'http://10.0.2.2:3000/api';

  final AuthService _authService = AuthService();

  Future<List<Map<String, String>>> getArticles(String category) async {
    try {
      final token = await _authService.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/articles/$category'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> articles = data['articles'];
        return articles.map<Map<String, String>>((a) => {
              'title': a['title'] ?? '',
              'description': a['description'] ?? '',
              'image': a['image'] ?? '',
              'date': a['date'] ?? '',
              'content': a['content'] ?? '',
            }).toList();
      }
      return [];
    } catch (e) {
      print('NewsService error: $e');
      return [];
    }
  }
}
