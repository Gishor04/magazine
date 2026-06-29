import 'package:flutter/material.dart';
import 'news_list_screen.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const NewsListScreen(
      category: 'education',
      displayName: 'Education',
      icon: Icons.school_rounded,
      color1: Color(0xFF047857),
      color2: Color(0xFF10B981),
    );
  }
}
