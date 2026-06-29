import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    final res = await ApiService.get(ApiConstants.adminDashboard);
    if (mounted) {
      setState(() {
        _loading = false;
        if (res['success'] == true) {
          _data = res;
        } else {
          _error = res['message'] ?? 'Failed to load dashboard';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline_rounded, size: 48, color: Colors.red.withOpacity(0.6)),
      const SizedBox(height: 16),
      Text(_error!, style: const TextStyle(color: Colors.red)),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: _load, child: const Text('Retry')),
    ]));

    final stats = _data!['stats'] as Map<String, dynamic>;
    final monthly = (_data!['monthlyStats'] as List?) ?? [];
    final recentUsers = (_data!['recentUsers'] as List?) ?? [];
    final topArticles = (_data!['topArticles'] as List?) ?? [];

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome
            Text('Dashboard Overview', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface)),
            const SizedBox(height: 4),
            Text('Welcome back! Here\'s what\'s happening today.', style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.5))),
            const SizedBox(height: 24),

            // Stats Grid
            _buildStatsGrid(stats, cs),
            const SizedBox(height: 28),

            // Chart
            if (monthly.isNotEmpty) ...[
              Text('Monthly Growth', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: cs.onSurface)),
              const SizedBox(height: 16),
              _buildChart(monthly, cs),
              const SizedBox(height: 28),
            ],

            // Recent Activity Row
            LayoutBuilder(
              builder: (_, constraints) {
                if (constraints.maxWidth > 700) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildRecentUsers(recentUsers, cs)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildTopArticles(topArticles, cs)),
                    ],
                  );
                }
                return Column(
                  children: [
                    _buildRecentUsers(recentUsers, cs),
                    const SizedBox(height: 16),
                    _buildTopArticles(topArticles, cs),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> stats, ColorScheme cs) {
    final items = [
      _StatInfo(label: 'Total Users', value: '${stats['totalUsers'] ?? 0}', icon: Icons.people_rounded, color: const Color(0xFF4F46E5), change: '+${stats['totalUsers'] ?? 0}'),
      _StatInfo(label: 'Published Articles', value: '${stats['totalArticles'] ?? 0}', icon: Icons.article_rounded, color: const Color(0xFF059669), change: 'Live'),
      _StatInfo(label: 'Member Posts', value: '${stats['totalPosts'] ?? 0}', icon: Icons.post_add_rounded, color: const Color(0xFFF59E0B), change: '${stats['pendingPosts'] ?? 0} pending'),
      _StatInfo(label: 'Total Comments', value: '${stats['totalComments'] ?? 0}', icon: Icons.comment_rounded, color: const Color(0xFF8B5CF6), change: 'All time'),
      _StatInfo(label: 'Categories', value: '${stats['totalCategories'] ?? 0}', icon: Icons.category_rounded, color: const Color(0xFFEC4899), change: 'Active'),
      _StatInfo(label: 'Messages', value: '${stats['totalMessages'] ?? 0}', icon: Icons.mail_rounded, color: const Color(0xFF14B8A6), change: '${stats['unreadMessages'] ?? 0} unread'),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width > 900 ? 3 : 2,
        childAspectRatio: 1.6,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _StatCard(info: items[i]),
    );
  }

  Widget _buildChart(List monthly, ColorScheme cs) {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline.withOpacity(0.1)),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (v) => FlLine(color: cs.outline.withOpacity(0.1), strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, getTitlesWidget: (v, _) => Text('${v.toInt()}', style: TextStyle(fontSize: 10, color: cs.onSurface.withOpacity(0.5))))),
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i >= 0 && i < monthly.length) {
                  return Text(monthly[i]['month'] ?? '', style: TextStyle(fontSize: 10, color: cs.onSurface.withOpacity(0.5)));
                }
                return const SizedBox.shrink();
              },
            )),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: monthly.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (e.value['users'] ?? 0).toDouble())).toList(),
              isCurved: true,
              color: const Color(0xFF4F46E5),
              barWidth: 2.5,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(show: true, color: const Color(0xFF4F46E5).withOpacity(0.08)),
            ),
            LineChartBarData(
              spots: monthly.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (e.value['articles'] ?? 0).toDouble())).toList(),
              isCurved: true,
              color: const Color(0xFF059669),
              barWidth: 2.5,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(show: true, color: const Color(0xFF059669).withOpacity(0.08)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentUsers(List users, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: cs.outline.withOpacity(0.1))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Users', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: cs.onSurface)),
          const SizedBox(height: 14),
          ...users.map((u) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: cs.primary.withOpacity(0.15),
                  backgroundImage: (u['avatar'] ?? '').isNotEmpty ? NetworkImage(u['avatar'] is String && (u['avatar'] as String).startsWith('http') ? u['avatar'] : 'http://localhost:3000${u['avatar']}') : null,
                  child: (u['avatar'] ?? '').isEmpty ? Text((u['username'] ?? 'U')[0].toUpperCase(), style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700, fontSize: 12)) : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u['username'] ?? '', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface)),
                      Text(u['email'] ?? '', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.5)), overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: (u['role'] == 'admin' ? Colors.orange : cs.primary).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(u['role'] ?? 'member', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: u['role'] == 'admin' ? Colors.orange : cs.primary)),
                ),
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildTopArticles(List articles, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: cs.outline.withOpacity(0.1))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top Articles', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: cs.onSurface)),
          const SizedBox(height: 14),
          ...articles.asMap().entries.map((e) {
            final a = e.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: e.key == 0 ? Colors.amber.withOpacity(0.2) : cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(child: Text('${e.key + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: e.key == 0 ? Colors.amber : cs.onSurface.withOpacity(0.5)))),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a['title'] ?? '', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.onSurface), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.remove_red_eye_outlined, size: 11, color: cs.onSurface.withOpacity(0.4)),
                            const SizedBox(width: 3),
                            Text('${a['views'] ?? 0}', style: TextStyle(fontSize: 10, color: cs.onSurface.withOpacity(0.4))),
                            const SizedBox(width: 8),
                            Icon(Icons.favorite_border_rounded, size: 11, color: cs.onSurface.withOpacity(0.4)),
                            const SizedBox(width: 3),
                            Text('${a['likesCount'] ?? 0}', style: TextStyle(fontSize: 10, color: cs.onSurface.withOpacity(0.4))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}

class _StatInfo {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String change;
  const _StatInfo({required this.label, required this.value, required this.icon, required this.color, required this.change});
}

class _StatCard extends StatelessWidget {
  final _StatInfo info;
  const _StatCard({required this.info});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: info.color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(info.icon, color: info.color, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: info.color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                child: Text(info.change, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: info.color)),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(info.value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: cs.onSurface)),
              Text(info.label, style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5))),
            ],
          ),
        ],
      ),
    );
  }
}
