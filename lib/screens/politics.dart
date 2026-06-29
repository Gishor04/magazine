import 'package:flutter/material.dart';
import 'news_list_screen.dart';

class PoliticsScreen extends StatelessWidget {
  const PoliticsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const NewsListScreen(
      category: 'politics',
      displayName: 'Politics',
      icon: Icons.account_balance_rounded,
      color1: Color(0xFFB91C1C),
      color2: Color(0xFFEF4444),
    );
  }
}
