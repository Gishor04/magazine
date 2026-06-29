import 'package:flutter/material.dart';
import 'news_list_screen.dart';

class IllegalNewsScreen extends StatelessWidget {
  const IllegalNewsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const NewsListScreen(
      category: 'illegal',
      displayName: 'Crime',
      icon: Icons.security_rounded,
      color1: Color(0xFF5B21B6),
      color2: Color(0xFF8B5CF6),
    );
  }
}
