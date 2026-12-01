import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';

/// Format angka dengan pemisah ribuan titik, mis. 8930 → "8.930".
String formatThousands(int value) => value
    .toString()
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

/// Kartu putih berjudul untuk satu bagian statistik.
class InsightCard extends StatelessWidget {
  const InsightCard(
      {super.key, required this.title, this.subtitle, required this.child});
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.figtree(15, weight: FontWeight.w700)),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!,
                style: AppText.figtree(12, color: AppColors.grey7a)),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// Grafik batang sederhana; batang tertinggi = 100% tinggi grafik.
class BarChart extends StatelessWidget {
  const BarChart({super.key, required this.values, required this.labels});
  final List<int> values;
  final List<String> labels;

  static const _height = 150.0;

  @override
  Widget build(BuildContext context) {
    final max = values.reduce((a, b) => a > b ? a : b);
    return SizedBox(
      height: _height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('${values[i]}',
                      style: AppText.figtree(11, weight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: values[i] / max),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    builder: (_, fraction, __) => Container(
                      constraints: const BoxConstraints(maxWidth: 34),
                      height: ((_height - 52) * fraction).clamp(4, _height),
                      decoration: const BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: BorderRadius.vertical(
                            top: Radius.circular(8),
                            bottom: Radius.circular(3)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(labels[i],
                      maxLines: 1,
                      style: AppText.figtree(11, color: AppColors.grey7a)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Batang horizontal persentase per emoji reaksi.
class ReactionShareChart extends StatelessWidget {
  const ReactionShareChart({super.key, required this.shares});

  /// Emoji → persen (0–100).
  final Map<String, int> shares;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final MapEntry(key: emoji, value: percent) in shares.entries)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: [
                SizedBox(
                    width: 24,
                    child: Text(emoji, style: const TextStyle(fontSize: 18))),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: percent / 100,
                      minHeight: 10,
                      backgroundColor: AppColors.divider,
                      valueColor: const AlwaysStoppedAnimation(AppColors.ink),
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Text('$percent%',
                      textAlign: TextAlign.right,
                      style: AppText.figtree(12, weight: FontWeight.w600)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
