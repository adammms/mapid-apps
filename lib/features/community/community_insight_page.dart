import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/features/activity/activity_routes.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/widgets/insight_charts.dart';

/// Rentang waktu statistik.
enum InsightPeriod { week, month, all }

/// Angka statistik untuk satu [InsightPeriod] (data contoh dari prototype).
class InsightStats {
  const InsightStats({
    required this.barValues,
    required this.barLabels,
    required this.barUnit,
    required this.activities,
    required this.reactions,
    required this.comments,
    required this.shares,
    required this.viewers,
  });

  final List<int> barValues;
  final List<String> barLabels;

  /// "hari", "minggu", atau "bulan" untuk judul grafik.
  final String barUnit;
  final int activities;
  final int reactions;
  final int comments;
  final int shares;
  final int viewers;

  static const byPeriod = {
    InsightPeriod.week: InsightStats(
      barValues: [3, 5, 2, 6, 4, 8, 7],
      barLabels: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
      barUnit: 'hari',
      activities: 4,
      reactions: 62,
      comments: 18,
      shares: 9,
      viewers: 412,
    ),
    InsightPeriod.month: InsightStats(
      barValues: [12, 18, 9, 22],
      barLabels: ['Mg 1', 'Mg 2', 'Mg 3', 'Mg 4'],
      barUnit: 'minggu',
      activities: 11,
      reactions: 248,
      comments: 71,
      shares: 33,
      viewers: 1680,
    ),
    InsightPeriod.all: InsightStats(
      barValues: [20, 34, 41, 28, 52, 61],
      barLabels: ['Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov'],
      barUnit: 'bulan',
      activities: 38,
      reactions: 1204,
      comments: 356,
      shares: 142,
      viewers: 8930,
    ),
  };

  /// Persentase tiap jenis reaksi.
  static const reactionShare = {'🔥': 46, '👍': 31, '😂': 14, '💡': 6, '📌': 3};
}

/// Statistik postingan pengguna di sebuah community.
class CommunityInsightPage extends StatefulWidget {
  const CommunityInsightPage({super.key, required this.id});
  final String id;

  @override
  State<CommunityInsightPage> createState() => _CommunityInsightPageState();
}

class _CommunityInsightPageState extends State<CommunityInsightPage> {
  InsightPeriod _period = InsightPeriod.month;

  static const _periods = [
    (InsightPeriod.week, '7 Hari'),
    (InsightPeriod.month, '30 Hari'),
    (InsightPeriod.all, 'Semua'),
  ];

  @override
  Widget build(BuildContext context) {
    final community = context.watch<CommunityProvider>().byId(widget.id);
    final stats = InsightStats.byPeriod[_period]!;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Column(
        children: [
          const PageHeader(title: 'Insight'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
              children: [
                Text.rich(TextSpan(
                  style: AppText.figtree(14),
                  children: [
                    const TextSpan(text: 'Statistik postingan kamu di '),
                    TextSpan(
                        text: community.name,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                )),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (period, label) in _periods)
                      AppFilterChip(
                        label: label,
                        selected: _period == period,
                        onTap: () => setState(() => _period = period),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                _KpiGrid(stats: stats),
                const SizedBox(height: 14),
                InsightCard(
                  title: 'Reaksi per ${stats.barUnit}',
                  subtitle:
                      '${formatThousands(stats.viewers)} orang melihat postinganmu',
                  child: BarChart(
                      values: stats.barValues, labels: stats.barLabels),
                ),
                const SizedBox(height: 14),
                const InsightCard(
                  title: 'Reaksi paling banyak',
                  child: ReactionShareChart(shares: InsightStats.reactionShare),
                ),
                const SizedBox(height: 14),
                InsightCard(
                  title: 'Postingan teratas',
                  child: _TopPosts(community: community),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Empat kotak angka utama (2×2).
class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.stats});
  final InsightStats stats;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Activity diposting', stats.activities),
      ('Total reaksi', stats.reactions),
      ('Komentar', stats.comments),
      ('Dibagikan', stats.shares),
    ];
    return GridView(
      // Tinggi tetap (bukan rasio) agar isi muat di semua lebar layar.
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 96,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final (label, value) in items)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.borderSoft),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label,
                    style: AppText.figtree(12, color: AppColors.grey7a)),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: value.toDouble()),
                  duration: const Duration(milliseconds: 500),
                  builder: (_, v, __) => Text(formatThousands(v.round()),
                      style: AppText.figtree(26, weight: FontWeight.w700)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TopPosts extends StatelessWidget {
  const _TopPosts({required this.community});
  final CommunityInfo community;

  @override
  Widget build(BuildContext context) {
    final top = [...community.posts]
      ..sort((a, b) => b.baseReactions.compareTo(a.baseReactions));
    if (top.isEmpty) {
      return Text('Belum ada postingan',
          style: AppText.figtree(13, color: AppColors.muted));
    }
    return Column(
      children: [
        for (final (i, Post post) in top.take(4).indexed)
          InkWell(
            onTap: () => openActivityDetail(context, post),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.surface)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                        color: AppColors.ink, shape: BoxShape.circle),
                    child: Center(
                      child: Text('${i + 1}',
                          style: AppText.figtree(13,
                              weight: FontWeight.w700, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(post.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                AppText.figtree(14, weight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(
                            '${post.baseReactions} reaksi · ${post.comments.length} komentar',
                            style:
                                AppText.figtree(12, color: AppColors.grey7a)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
