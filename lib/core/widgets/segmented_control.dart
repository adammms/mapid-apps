import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';
import 'package:mapid_apps/core/theme/app_text.dart';
import 'package:mapid_apps/core/widgets/app_icon.dart';

/// Satu pilihan di [SegmentedControl].
class Segment<T> {
  const Segment(this.value, this.label, {this.icon});
  final T value;
  final String label;
  final AppIcons? icon;
}

/// Pilihan berbentuk pil dalam wadah abu.
///
/// [dark] = pilihan aktif hitam (mis. Public/Private); selain itu putih
/// dengan bayangan halus (mis. Members/Other).
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.dark = false,
    this.height = 42,
  });

  final List<Segment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool dark;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: dark ? AppColors.border : AppColors.divider,
        borderRadius: BorderRadius.circular(height / 2 + 5),
      ),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
                child: _SegmentButton(
              segment: s,
              selected: s.value == selected,
              dark: dark,
              height: height,
              onTap: () => onChanged(s.value),
            )),
        ],
      ),
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.segment,
    required this.selected,
    required this.dark,
    required this.height,
    required this.onTap,
  });

  final Segment<T> segment;
  final bool selected;
  final bool dark;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected
        ? (dark ? Colors.white : AppColors.ink)
        : (dark ? AppColors.ink : AppColors.muted2);
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: height,
          decoration: BoxDecoration(
            color: selected
                ? (dark ? AppColors.ink : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(height / 2),
            boxShadow: selected && !dark
                ? [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: .06),
                        blurRadius: 8,
                        offset: const Offset(0, 2)),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (segment.icon != null) ...[
                AppIcon(segment.icon!, size: 14, color: fg),
                const SizedBox(width: 6),
              ],
              Text(segment.label,
                  style:
                      AppText.figtree(14, weight: FontWeight.w500, color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
