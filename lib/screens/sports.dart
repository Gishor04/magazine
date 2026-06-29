import 'package:flutter/material.dart';
import 'news_list_screen.dart';

class SportScreen extends StatelessWidget {
  const SportScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const NewsListScreen(
      category: 'sports',
      displayName: 'Sports',
      icon: Icons.sports_soccer_rounded,
      color1: Color(0xFF1D4ED8),
      color2: Color(0xFF3B82F6),
    );
  }
}
