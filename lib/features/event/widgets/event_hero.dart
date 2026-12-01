import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';

/// Poster event besar di bagian atas Detail Event, dengan cuplikan peta
/// kecil di pojok kanan bawah (ketuk untuk melihat lokasi).
class EventHero extends StatelessWidget {
  const EventHero({
    super.key,
    required this.image,
    required this.height,
    required this.onMapTap,
  });

  final String image;
  final double height;
  final VoidCallback onMapTap;

  /// Jarak cuplikan peta dari tepi bawah. Lebih besar dari lengkung sheet
  /// putih yang menutupi bagian bawah poster.
  static const _mapBottomInset = 60.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AppAssets.image(image),
              fit: BoxFit.cover, alignment: Alignment.topCenter),
          Positioned(
            right: 20,
            bottom: _mapBottomInset,
            child: Semantics(
              button: true,
              label: 'Lihat lokasi event',
              child: Pressable(
                onTap: onMapTap,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: .25),
                          blurRadius: 8),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child:
                      Image.asset(AppAssets.image('locmap'), fit: BoxFit.cover),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
