import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/shared/activity/activity_media_carousel.dart';

/// Basemap 430×932 (sama dengan layar Maps) yang diskalakan memenuhi layar,
/// dengan titik lokasi di koordinat basemap ([dotX], [dotY]).
class StaticMap extends StatelessWidget {
  const StaticMap({
    super.key,
    required this.dotX,
    required this.dotY,
    this.showPois = true,
    this.dotKey,
  });

  static const mapWidth = 430.0;
  static const mapHeight = 932.0;

  final double dotX;
  final double dotY;
  final bool showPois;

  /// Ganti key ini untuk memutar ulang animasi "memantul" pada titik.
  final Key? dotKey;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: mapWidth,
        height: mapHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Image.asset(AppAssets.image('basemap'),
                width: mapWidth, height: mapHeight, fit: BoxFit.fill),
            if (showPois)
              Positioned(
                left: 5,
                top: 140,
                child:
                    Image.asset(AppAssets.png('pois'), width: 365, height: 401),
              ),
            Positioned(
              left: dotX - 9,
              top: dotY - 9,
              child: TweenAnimationBuilder<double>(
                key: dotKey,
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutBack,
                builder: (_, t, child) => Transform.translate(
                  offset: Offset(0, -14 * (1 - t)),
                  child: Opacity(opacity: t.clamp(0, 1), child: child),
                ),
                child: const LocationDot(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
