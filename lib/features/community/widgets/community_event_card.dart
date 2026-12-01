import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/shared/event/event_widgets.dart';

/// Kartu event di tab Event halaman community.
class CommunityEventCard extends StatelessWidget {
  const CommunityEventCard(
      {super.key, required this.event, required this.onTap});

  final CommEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.borderSoft),
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EventCover(image: event.image, status: event.status),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title,
                      style: AppText.figtree(18, weight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  EventInfoRow(
                      icon: AppIcons.users,
                      text: '${event.people} People Attended'),
                  const SizedBox(height: 8),
                  EventInfoRow(icon: AppIcons.calendar, text: event.date),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
