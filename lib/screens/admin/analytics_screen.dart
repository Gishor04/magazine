import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await ApiService.get(ApiConstants.adminAnalytics);
    if (mounted) setState(() {
      _loading = false;
      if (res['success'] == true) _data = res;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_data == null) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline_rounded, size: 48, color: Colors.red.withOpacity(0.5)),
      const SizedBox(height: 12),
      const Text('Failed to load analytics'),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: _load, child: const Text('Retry')),
    ]));

    final topArticles = (_data!['topArticles'] as List?) ?? [];
    final categoryStats = (_data!['categoryStats'] as List?) ?? [];
    final articlesByStatus = _data!['articlesByStatus'] as Map? ?? {};
    final postsByStatus = _data!['postsByStatus'] as Map? ?? {};

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Analytics & Reports', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface)),
            const SizedBox(height: 4),
            Text('Insights about your magazine performance.', style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.5))),
            const SizedBox(height: 24),

            // Status breakdown row
            LayoutBuilder(builder: (_, c) {
              final wide = c.maxWidth > 600;
              final widgets = [
                Expanded(child: _buildStatusCard('Articles by Status', articlesByStatus, {'published': Colors.green, 'draft': Colors.orange, 'archived': Colors.grey}, cs)),
                if (wide) const SizedBox(width: 16),
                Expanded(child: _buildStatusCard('Posts by Status', postsByStatus, {'approved': Colors.green, 'pending': Colors.orange, 'rejected': Colors.red}, cs)),
              ];
              return wide ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: widgets) : Column(children: [...widgets.map((w) => w is SizedBox ? const SizedBox(height: 16) : w)]);
            }),
            const SizedBox(height: 24),

            // Category distribution
            if (categoryStats.isNotEmpty) ...[
              Text('Articles by Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: cs.onSurface)),
              const SizedBox(height: 16),
              _buildCategoryChart(categoryStats, cs),
              const SizedBox(height: 24),
            ],

            // Top articles
            if (topArticles.isNotEmpty) ...[
              Text('Top Articles by Views', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: cs.onSurface)),
              const SizedBox(height: 16),
              _buildTopArticles(topArticles, cs),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String title, Map data, Map<String, Color> colorMap, ColorScheme cs) {
    final total = data.values.fold<int>(0, (sum, v) => sum + (v as int? ?? 0));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: cs.outline.withOpacity(0.1))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: cs.onSurface)),
          const SizedBox(height: 4),
          Text('Total: $total', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.4))),
          const SizedBox(height: 14),
          ...data.entries.map((e) {
            final count = e.value as int? ?? 0;
            final pct = total > 0 ? count / total : 0.0;
            final color = colorMap[e.key] ?? cs.primary;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(e.key[0].toUpperCase() + e.key.substring(1), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurface.withOpacity(0.8))),
                    const Spacer(),
                    Text('$count', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
                  ]),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: pct, backgroundColor: color.withOpacity(0.1), valueColor: AlwaysStoppedAnimation(color), minHeight: 5),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildCategoryChart(List stats, ColorScheme cs) {
    final colors = [const Color(0xFF4F46E5), const Color(0xFF059669), const Color(0xFFF59E0B), const Color(0xFF8B5CF6), const Color(0xFFEC4899), const Color(0xFF14B8A6), const Color(0xFFEF4444), const Color(0xFF0EA5E9)];
    final maxVal = stats.fold<num>(0, (m, s) => (s['count'] as num? ?? 0) > m ? (s['count'] as num) : m);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: cs.outline.withOpacity(0.1))),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (maxVal * 1.2).toDouble(),
                barTouchData: BarTouchData(touchTooltipData: BarTouchTooltipData(getTooltipItem: (g, gi, rod, ri) => BarTooltipItem('${stats[gi]['_id'] ?? ''}\n${rod.toY.toInt()}', const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)))),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, getTitlesWidget: (v, _) => Text('${v.toInt()}', style: TextStyle(fontSize: 9, color: cs.onSurface.withOpacity(0.4))))),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, _) {
                    final i = v.toInt();
                    if (i >= 0 && i < stats.length) {
                      final name = (stats[i]['_id'] ?? '') as String;
                      return Padding(padding: const EdgeInsets.only(top: 4), child: Text(name.length > 8 ? '${name.substring(0, 8)}...' : name, style: TextStyle(fontSize: 9, color: cs.onSurface.withOpacity(0.5))));
                    }
                    return const SizedBox.shrink();
                  })),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(drawVerticalLine: false, horizontalInterval: maxVal > 0 ? (maxVal / 4).toDouble() : 1, getDrawingHorizontalLine: (v) => FlLine(color: cs.outline.withOpacity(0.1), strokeWidth: 1)),
                barGroups: stats.asMap().entries.map((e) => BarChartGroupData(x: e.key, barRods: [
                  BarChartRodData(toY: (e.value['count'] as num? ?? 0).toDouble(), color: colors[e.key % colors.length], width: 20, borderRadius: const BorderRadius.vertical(top: Radius.circular(6))),
                ])).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: stats.asMap().entries.map((e) => Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: colors[e.key % colors.length], borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 4),
              Text('${e.value['_id'] ?? 'Unknown'} (${e.value['count'] ?? 0})', style: TextStyle(fontSize: 10, color: cs.onSurface.withOpacity(0.6))),
            ])).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopArticles(List articles, ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: cs.outline.withOpacity(0.1))),
      child: Column(
        children: articles.asMap().entries.map((e) {
          final a = e.value;
          final isFirst = e.key == 0;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(border: e.key < articles.length - 1 ? Border(bottom: BorderSide(color: cs.outline.withOpacity(0.08))) : null),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isFirst ? Colors.amber.withOpacity(0.2) : e.key == 1 ? Colors.grey.withOpacity(0.15) : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(child: Text('${e.key + 1}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: isFirst ? Colors.amber : cs.onSurface.withOpacity(0.6)))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a['title'] ?? '', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 3),
                      Row(children: [
                        Icon(Icons.remove_red_eye_outlined, size: 12, color: cs.onSurface.withOpacity(0.4)),
                        const SizedBox(width: 3),
                        Text('${a['views'] ?? 0} views', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
                        const SizedBox(width: 10),
                        Icon(Icons.favorite_border_rounded, size: 12, color: cs.onSurface.withOpacity(0.4)),
                        const SizedBox(width: 3),
                        Text('${a['likesCount'] ?? 0}', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
                        const SizedBox(width: 10),
                        Icon(Icons.comment_outlined, size: 12, color: cs.onSurface.withOpacity(0.4)),
                        const SizedBox(width: 3),
                        Text('${a['commentsCount'] ?? 0}', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
                      ]),
                    ],
                  ),
                ),
                if ((a['categoryName'] ?? '').isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: cs.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                    child: Text(a['categoryName'], style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: cs.primary)),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
