import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../constants/api_constants.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _token;
  String? _error;
  List<dynamic> _bookmarks = [];

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get token => _token;
  String? get error => _error;
  bool get isAuthenticated => _status == AuthStatus.authenticated && _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  List<dynamic> get bookmarks => _bookmarks;

  Future<void> init() async {
    _status = AuthStatus.loading;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');
      if (_token == null) {
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return;
      }
      await fetchMe();
    } catch (_) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  Future<void> fetchMe() async {
    final res = await ApiService.get(ApiConstants.me);
    if (res['success'] == true) {
      _user = UserModel.fromJson(res['user']);
      _status = AuthStatus.authenticated;
    } else {
      await logout();
    }
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.post(
        ApiConstants.login,
        {'email': email, 'password': password},
        auth: false,
      );
      if (res['success'] == true) {
        _token = res['token'];
        _user = UserModel.fromJson(res['user']);
        _status = AuthStatus.authenticated;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        notifyListeners();
        return {'success': true};
      } else {
        _error = res['message'] ?? 'Login failed';
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return {'success': false, 'message': _error};
      }
    } catch (e) {
      _error = 'Network error. Please try again.';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return {'success': false, 'message': _error};
    }
  }

  Future<Map<String, dynamic>> register(String username, String email, String password) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.post(
        ApiConstants.register,
        {'username': username, 'email': email, 'password': password},
        auth: false,
      );
      if (res['success'] == true) {
        _token = res['token'];
        _user = UserModel.fromJson(res['user']);
        _status = AuthStatus.authenticated;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        notifyListeners();
        return {'success': true};
      } else {
        _error = res['message'] ?? 'Registration failed';
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return {'success': false, 'message': _error};
      }
    } catch (e) {
      _error = 'Network error. Please try again.';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return {'success': false, 'message': _error};
    }
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    _status = AuthStatus.unauthenticated;
    _bookmarks = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    notifyListeners();
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final res = await ApiService.put(ApiConstants.updateProfile, data);
    if (res['success'] == true) {
      _user = UserModel.fromJson(res['user']);
      notifyListeners();
      return {'success': true};
    }
    return {'success': false, 'message': res['message'] ?? 'Update failed'};
  }

  Future<Map<String, dynamic>> changePassword(String oldPassword, String newPassword) async {
    return await ApiService.post(
      ApiConstants.changePassword,
      {'oldPassword': oldPassword, 'newPassword': newPassword},
    );
  }

  void updateUserAvatar(String avatarUrl) {
    if (_user != null) {
      _user = _user!.copyWith(avatar: avatarUrl);
      notifyListeners();
    }
  }

  Future<void> loadBookmarks() async {
    final res = await ApiService.get(ApiConstants.bookmarks);
    if (res['success'] == true) {
      _bookmarks = res['bookmarks'] ?? [];
      notifyListeners();
    }
  }

  bool isBookmarked(String articleId) {
    return _bookmarks.any((b) => (b['_id'] ?? b['id']) == articleId);
  }
}
