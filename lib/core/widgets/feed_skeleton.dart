import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';

/// Placeholder berkilau (shimmer) yang tampil saat feed sedang dimuat.
class FeedSkeleton extends StatefulWidget {
  const FeedSkeleton({super.key, this.itemCount = 2});

  final int itemCount;

  @override
  State<FeedSkeleton> createState() => _FeedSkeletonState();
}

class _FeedSkeletonState extends State<FeedSkeleton>
    with SingleTickerProviderStateMixin {
  late final _shimmer = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat();

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final width = box.maxWidth - 36;
      return Column(
        children: [
          for (var i = 0; i < widget.itemCount; i++)
            Container(
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
              decoration: const BoxDecoration(
                border:
                    Border(bottom: BorderSide(color: AppColors.gap, width: 10)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bar(width * .55, 16, 10),
                  const SizedBox(height: 12),
                  _bar(width * .8, 12, 10),
                  const SizedBox(height: 18),
                  _bar(double.infinity, 180, 20),
                ],
              ),
            ),
        ],
      );
    });
  }

  /// Satu balok abu dengan gradien yang bergerak dari kiri ke kanan.
  Widget _bar(double width, double height, double radius) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (_, __) {
        final shift = 2 * _shimmer.value - 1;
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment(-2 + 2 * shift, 0),
              end: Alignment(2 * shift, 0),
              colors: const [
                Color(0xFFEEEEEE),
                Color(0xFFF6F6F6),
                Color(0xFFEEEEEE),
              ],
            ),
          ),
        );
      },
    );
  }
}
