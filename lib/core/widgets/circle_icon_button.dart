import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';
import 'package:mapid_apps/core/widgets/app_icon.dart';

/// Tombol ikon bulat bergaris (default 38px), dipakai di header layar.
///
/// Contoh: tombol kembali, cari, dan notifikasi.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 38,
    this.iconSize = 20,
    this.borderColor = AppColors.muted2,
    this.semanticLabel,
  });

  final AppIcons icon;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final Color borderColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.white,
        shape: CircleBorder(side: BorderSide(color: borderColor)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(child: AppIcon(icon, size: iconSize)),
          ),
        ),
      ),
    );
  }
}
