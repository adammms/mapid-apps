import 'package:flutter/material.dart';

import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/features/activity/activity_place.dart';
import 'package:mapid_apps/features/activity/widgets/static_map.dart';

/// Peta layar penuh yang menandai lokasi sebuah activity.
class ActivityLocationPage extends StatelessWidget {
  const ActivityLocationPage({super.key, required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final place = placeForActivity(post);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: StaticMap(
                dotX: place.x + 10, dotY: place.y + 12, showPois: false),
          ),
          Positioned(
            left: 25,
            top: MediaQuery.of(context).padding.top + 12,
            child: CircleIconButton(
              icon: AppIcons.back,
              size: 53,
              borderColor: Colors.transparent,
              semanticLabel: 'Kembali',
              onTap: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}
