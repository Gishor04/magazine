import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/article_provider.dart';
import '../../widgets/article_card.dart';
import 'article_detail_screen.dart';

class ArticlesListScreen extends StatelessWidget {
  final String? categorySlug;
  final String? title;

  const ArticlesListScreen({super.key, this.categorySlug, this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title ?? 'Articles')),
      body: Consumer<ArticleProvider>(
        builder: (context, provider, _) {
          if (provider.loading && provider.articles.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.articles.isEmpty) {
            return const Center(child: Text('No articles found'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemCount: provider.articles.length,
            itemBuilder: (_, i) => ArticleCard(
              article: provider.articles[i],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ArticleDetailScreen(articleId: provider.articles[i].id)),
              ),
            ),
          );
        },
      ),
    );
  }
}
