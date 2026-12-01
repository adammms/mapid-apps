import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';

/// Lingkaran pilihan (radio) bergaya prototype: hitam dengan titik putih
/// saat [selected].
class RadioDot extends StatelessWidget {
  const RadioDot({super.key, required this.selected, this.size = 20});

  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.ink : Colors.transparent,
        border: Border.all(
            color: selected ? AppColors.ink : const Color(0xFFC9C9C9),
            width: 1.5),
      ),
      child: selected
          ? Center(
              child: Container(
                width: size * .4,
                height: size * .4,
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
              ),
            )
          : null,
    );
  }
}
