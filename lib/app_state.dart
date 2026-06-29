import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
final ValueNotifier<List<Map<String, String>>> bookmarksNotifier =
    ValueNotifier([]);

Future<void> loadAppState() async {
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDarkMode') ?? false;
  themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;

  final json = prefs.getString('bookmarks');
  if (json != null) {
    final list = jsonDecode(json) as List;
    bookmarksNotifier.value =
        list.map((e) => Map<String, String>.from(e)).toList();
  }
}

Future<void> toggleTheme() async {
  final isDark = themeNotifier.value == ThemeMode.dark;
  themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('isDarkMode', !isDark);
}

bool isBookmarked(Map<String, String> article) =>
    bookmarksNotifier.value.any((a) => a['title'] == article['title']);

Future<void> toggleBookmark(Map<String, String> article) async {
  final current = List<Map<String, String>>.from(bookmarksNotifier.value);
  if (isBookmarked(article)) {
    current.removeWhere((a) => a['title'] == article['title']);
  } else {
    current.add(article);
  }
  bookmarksNotifier.value = List.unmodifiable(current);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('bookmarks', jsonEncode(current));
}
