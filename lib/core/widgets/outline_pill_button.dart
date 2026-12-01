import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';
import 'package:mapid_apps/core/theme/app_text.dart';
import 'package:mapid_apps/core/widgets/app_icon.dart';

/// Tombol pil bergaris, mis. "View detail →" atau "Lihat community".
class OutlinePillButton extends StatelessWidget {
  const OutlinePillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.showArrow = false,
    this.borderColor = AppColors.border,
    this.fontSize = 13,
  });

  final String label;
  final VoidCallback onTap;
  final bool showArrow;
  final Color borderColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: BorderSide(color: borderColor),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        minimumSize: const Size(0, 36),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: AppText.figtree(fontSize, weight: FontWeight.w600)),
          if (showArrow) ...[
            const SizedBox(width: 6),
            const AppIcon(AppIcons.arrowRight, size: 14),
          ],
        ],
      ),
    );
  }
}
