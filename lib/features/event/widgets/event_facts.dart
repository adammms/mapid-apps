import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';

/// Baris fakta event: ikon putih dalam lingkaran hitam 40px, label kecil,
/// dan nilai tebal (mis. "People Attended" / "100+").
class EventFactTile extends StatelessWidget {
  const EventFactTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final AppIcons icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration:
              const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
          child: Center(child: AppIcon(icon, size: 18, color: Colors.white)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.figtree(12)),
              const SizedBox(height: 2),
              Text(value, style: AppText.figtree(15, weight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tumpukan 3 avatar teman yang ikut + lingkaran "+N" untuk sisanya.
class AttendeeStack extends StatelessWidget {
  const AttendeeStack({super.key, required this.count});

  /// Total teman yang ikut.
  final int count;

  static const _size = 28.0;
  static const _overlap = 18.0;
  static const _shown = 3;

  @override
  Widget build(BuildContext context) {
    final avatars = count < _shown ? count : _shown;
    final rest = count - avatars;
    final circles = avatars + (rest > 0 ? 1 : 0);

    Widget ring(Widget child) => Container(
          width: _size,
          height: _size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.5),
          ),
          child: ClipOval(child: child),
        );

    return SizedBox(
      width: circles == 0 ? 0 : _size + (circles - 1) * _overlap,
      height: _size,
      child: Stack(
        children: [
          for (var i = 0; i < avatars; i++)
            Positioned(
              left: i * _overlap,
              child: ring(Avatar(DummyData.p(i + 1), size: _size)),
            ),
          if (rest > 0)
            Positioned(
              left: avatars * _overlap,
              child: ring(Container(
                color: AppColors.surface,
                alignment: Alignment.center,
                child: Text('+$rest',
                    style: AppText.figtree(10, weight: FontWeight.w600)),
              )),
            ),
        ],
      ),
    );
  }
}
