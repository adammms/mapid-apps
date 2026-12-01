import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';

/// Gambar event (175px) dengan label status di pojok kiri atas.
/// Status "ENDED" berwarna abu, selain itu biru.
class EventCover extends StatelessWidget {
  const EventCover({
    super.key,
    required this.image,
    required this.status,
    this.height = 175,
  });

  final String image;
  final String status;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AppAssets.image(image), fit: BoxFit.cover),
          Positioned(left: 20, top: 20, child: EventStatusPill(status)),
        ],
      ),
    );
  }
}

/// Label status event berbentuk pil: biru untuk "UPCOMING", abu untuk
/// "ENDED".
class EventStatusPill extends StatelessWidget {
  const EventStatusPill(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final ended = status == 'ENDED';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: ended ? AppColors.muted : AppColors.blue,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(status,
          style: AppText.figtree(11,
              weight: FontWeight.w700, color: Colors.white)),
    );
  }
}

/// Baris info event: ikon dalam lingkaran hitam + teks
/// (mis. "100+ People Attended").
class EventInfoRow extends StatelessWidget {
  const EventInfoRow({super.key, required this.icon, required this.text});

  final AppIcons icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration:
              const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
          child: Center(child: AppIcon(icon, size: 12, color: Colors.white)),
        ),
        const SizedBox(width: 10),
        Flexible(child: Text(text, style: AppText.figtree(13))),
      ],
    );
  }
}
