import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/shared/sheets/report_sheet.dart';

/// Tombol titik tiga (⋯) yang membuka menu "Report Activity".
class ReportMenuButton extends StatelessWidget {
  const ReportMenuButton({super.key, required this.activityTitle});

  final String activityTitle;

  @override
  Widget build(BuildContext context) {
    return AnchoredPopup(
      targetAnchor: Alignment.bottomRight,
      followerAnchor: Alignment.topRight,
      offset: const Offset(0, 10),
      builder: (_, toggle) => Semantics(
        button: true,
        label: 'Opsi',
        child: Pressable(
          onTap: toggle,
          child: const SizedBox(
              width: 24, height: 24, child: AppIcon(AppIcons.dots)),
        ),
      ),
      popupBuilder: (_, hide) => PopupMenuCard(children: [
        InkWell(
          onTap: () {
            hide();
            showReportSheet(context, activityTitle);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Report Activity',
                style: AppText.figtree(14,
                    weight: FontWeight.w500, color: AppColors.red)),
          ),
        ),
      ]),
    );
  }
}
