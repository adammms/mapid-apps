import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/app_colors.dart';
import 'package:mapid_apps/core/theme/app_text.dart';

/// Kotak abu berisi ilustrasi astronot, judul, dan pesan.
///
/// Dipakai saat hasil pencarian atau daftar kosong.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.imageSize = 240,
    this.action,
    this.margin = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  });

  final String title;
  final String message;
  final double imageSize;

  /// Tombol opsional di bawah pesan (mis. "Create Activity").
  final Widget? action;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Image.asset(AppAssets.image('astro'),
              width: imageSize, height: imageSize * .975),
          const SizedBox(height: 14),
          Text(title,
              textAlign: TextAlign.center,
              style: AppText.figtree(20, weight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(message,
              textAlign: TextAlign.center,
              style: AppText.figtree(15, height: 1.4)),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ],
      ),
    );
  }
}
