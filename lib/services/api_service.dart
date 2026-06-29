import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class ApiService {
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<Map<String, String>> headers({bool withAuth = true}) async {
    final h = {'Content-Type': 'application/json'};
    if (withAuth) {
      final token = await getToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  static Future<Map<String, dynamic>> get(String url, {bool auth = true}) async {
    try {
      final res = await http.get(Uri.parse(url), headers: await headers(withAuth: auth));
      return _parse(res);
    } catch (e) {
      return {'error': true, 'message': 'Network error: $e'};
    }
  }

  static Future<Map<String, dynamic>> post(String url, Map<String, dynamic> body, {bool auth = true}) async {
    try {
      final res = await http.post(
        Uri.parse(url),
        headers: await headers(withAuth: auth),
        body: jsonEncode(body),
      );
      return _parse(res);
    } catch (e) {
      return {'error': true, 'message': 'Network error: $e'};
    }
  }

  static Future<Map<String, dynamic>> put(String url, Map<String, dynamic> body, {bool auth = true}) async {
    try {
      final res = await http.put(
        Uri.parse(url),
        headers: await headers(withAuth: auth),
        body: jsonEncode(body),
      );
      return _parse(res);
    } catch (e) {
      return {'error': true, 'message': 'Network error: $e'};
    }
  }

  static Future<Map<String, dynamic>> delete(String url, {bool auth = true}) async {
    try {
      final res = await http.delete(Uri.parse(url), headers: await headers(withAuth: auth));
      return _parse(res);
    } catch (e) {
      return {'error': true, 'message': 'Network error: $e'};
    }
  }

  static Map<String, dynamic> _parse(http.Response res) {
    try {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return {'success': true, ...data};
      } else {
        return {'error': true, 'statusCode': res.statusCode, 'message': data['message'] ?? 'Request failed', ...data};
      }
    } catch (e) {
      return {'error': true, 'message': 'Failed to parse response'};
    }
  }
}
