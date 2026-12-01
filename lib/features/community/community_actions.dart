import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/features/community/widgets/community_avatar.dart';
import 'package:mapid_apps/shared/sheets/share_dialog.dart';

/// Membuka dialog "Share Community" berisi link community.
void shareCommunity(BuildContext context, CommunityInfo c) {
  showShareLinkDialog(
    context,
    title: 'Share Community',
    label: 'Community Link',
    link: 'https://community.apps/${c.slug}',
    copiedMessage: 'Link community disalin',
    header: Row(
      children: [
        CommunityCircleAvatar(c, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.name, style: AppText.figtree(15, weight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text('${c.memberCount} Members · ${c.activityCount} Activity',
                  style: AppText.figtree(12, color: AppColors.grey7a)),
            ],
          ),
        ),
      ],
    ),
  );
}
