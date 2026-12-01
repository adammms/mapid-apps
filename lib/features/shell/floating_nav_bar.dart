import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';
import 'package:mapid_apps/data/dummy_data.dart';

/// Navbar melayang: Home · Maps · (Mission) · Community · Profile.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.index,
    required this.onTap,
  });

  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 370,
      height: 124,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 52,
            height: 72,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(36),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .14),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 52,
            height: 72,
            child: Row(
              children: [
                _item(0, 'Home', AppIcons.navHome),
                _item(1, 'Maps', AppIcons.navMaps),
                const SizedBox(width: 90),
                _item(3, 'Community', AppIcons.navCommunity),
                _profileItem(),
              ],
            ),
          ),
          Positioned(
            left: 151,
            top: 22,
            child: Pressable(
              onTap: () => onTap(2),
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .18),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Center(
                  child:
                      AppIcon(AppIcons.rocket, size: 30, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, bool active) => Text(
        text,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
        style: AppText.figtree(12.5,
            weight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? AppColors.ink : AppColors.muted2),
      );

  Widget _item(int i, String label, AppIcons icon) {
    final active = index == i;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: Pressable(
          onTap: () => onTap(i),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(
                icon,
                size: 24,
                color: active ? AppColors.ink : AppColors.muted2,
              ),
              const SizedBox(height: 6),
              _label(label, active),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileItem() {
    final active = index == 4;
    return Expanded(
      child: Pressable(
        onTap: () => onTap(4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: active ? AppColors.ink : Colors.transparent,
                    width: 1.5),
              ),
              child: const Avatar(DummyData.me, size: 22),
            ),
            const SizedBox(height: 4),
            _label('Profile', active),
          ],
        ),
      ),
    );
  }
}
