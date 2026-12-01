import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';

/// Bar bawah halaman community: Home · Maps · Create · Insight · Chat.
class CommunityBottomBar extends StatelessWidget {
  const CommunityBottomBar({
    super.key,
    required this.onHome,
    required this.onMaps,
    required this.onCreateActivity,
    required this.onInsight,
    required this.onChat,
  });

  final VoidCallback onHome;
  final VoidCallback onMaps;
  final VoidCallback onCreateActivity;
  final VoidCallback onInsight;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(18, 12, 18, bottom > 0 ? bottom : 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.borderSoft)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BarButton(icon: AppIcons.barHome, label: 'Home', onTap: onHome),
          _BarButton(icon: AppIcons.barMap, label: 'Maps', onTap: onMaps),
          _BarButton(
              icon: AppIcons.barAdd,
              label: 'Create Activity',
              onTap: onCreateActivity,
              iconSize: 28),
          _BarButton(
              icon: AppIcons.barInsight, label: 'Insight', onTap: onInsight),
          _BarButton(icon: AppIcons.barChat, label: 'Chat', onTap: onChat),
        ],
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconSize = 26,
  });

  final AppIcons icon;
  final String label;
  final VoidCallback onTap;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Center(child: AppIcon(icon, size: iconSize)),
          ),
        ),
      ),
    );
  }
}
