import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/article_provider.dart';
import '../../widgets/article_card.dart';
import '../article/article_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  bool _searching = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    setState(() => _searching = query.isNotEmpty);
    context.read<ArticleProvider>().setSearch(query);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<ArticleProvider>();

    return Scaffold(
      backgroundColor: cs.surfaceContainerHighest,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: TextField(
          controller: _ctrl,
          autofocus: false,
          onChanged: _onSearch,
          decoration: InputDecoration(
            hintText: 'Search articles, topics, authors...',
            filled: true,
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            suffixIcon: _searching
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    onPressed: () {
                      _ctrl.clear();
                      _onSearch('');
                    },
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: _CategoryFilterBar(),
        ),
      ),
      body: _searching || provider.selectedCategory.isNotEmpty
          ? _buildResults(provider)
          : _buildSuggestionsView(context, cs),
    );
  }

  Widget _buildResults(ArticleProvider provider) {
    if (provider.loading && provider.articles.isEmpty) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => const SkeletonCard(),
      );
    }
    if (provider.articles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text('No results found', style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
            const SizedBox(height: 8),
            Text('Try different keywords or filters', style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4))),
          ],
        ),
      );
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
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleDetailScreen(articleId: provider.articles[i].id))),
      ),
    );
  }

  Widget _buildSuggestionsView(BuildContext context, ColorScheme cs) {
    final tags = ['Technology', 'Sports', 'Politics', 'Health', 'Business', 'Entertainment', 'Education', 'Crime'];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Popular Topics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: tags.map((tag) => GestureDetector(
              onTap: () {
                _ctrl.text = tag;
                _onSearch(tag);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: cs.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: cs.primary.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.tag_rounded, size: 14, color: cs.primary),
                    const SizedBox(width: 6),
                    Text(tag, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.primary)),
                  ],
                ),
              ),
            )).toList(),
          ),
          const SizedBox(height: 32),
          Text('Trending Searches', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 14),
          ...['GPT-6', 'Oscar 2026', 'World Cup', 'Climate Summit', 'Election 2026', 'Cancer Treatment'].map(
            (t) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.trending_up_rounded, color: Colors.orange, size: 20),
              title: Text(t, style: TextStyle(fontSize: 14, color: cs.onSurface)),
              onTap: () {
                _ctrl.text = t;
                _onSearch(t);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryFilterBar extends StatefulWidget {
  @override
  State<_CategoryFilterBar> createState() => _CategoryFilterBarState();
}

class _CategoryFilterBarState extends State<_CategoryFilterBar> {
  String _sel = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cats = context.watch<ArticleProvider>().categories;
    final all = [{'name': 'All', 'slug': ''}, ...cats.map((c) => {'name': c.name, 'slug': c.slug})];

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: all.length,
        itemBuilder: (_, i) {
          final cat = all[i];
          final isSelected = _sel == cat['slug'];
          return GestureDetector(
            onTap: () {
              setState(() => _sel = cat['slug']!);
              context.read<ArticleProvider>().setCategory(cat['slug']!);
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? cs.primary : cs.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isSelected ? cs.primary : cs.outline.withOpacity(0.3)),
              ),
              child: Text(
                cat['name']!,
                style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? Colors.white : cs.onSurface),
              ),
            ),
          );
        },
      ),
    );
  }
}
