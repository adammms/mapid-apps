import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/features/community/widgets/community_avatar.dart';

/// Bagian atas halaman community: cover, avatar, nama, deskripsi,
/// statistik, dan tab Activity / Event.
class CommunityHeader extends StatelessWidget {
  const CommunityHeader({
    super.key,
    required this.community,
    required this.showingEvents,
    required this.onTabChanged,
    required this.onMore,
    required this.onShare,
  });

  final CommunityInfo community;
  final bool showingEvents;

  /// `true` = tab Event, `false` = tab Activity.
  final ValueChanged<bool> onTabChanged;
  final VoidCallback onMore;
  final VoidCallback onShare;

  static const _coverHeight = 230.0;

  /// Seberapa jauh kartu putih menutupi bagian bawah cover.
  static const _sheetOverlap = 38.0;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Cover(
          community: community,
          height: _coverHeight + top - _sheetOverlap,
          coverHeight: _coverHeight + top,
          onMore: onMore,
        ),
        _InfoCard(community: community, onShare: onShare),
        _Tabs(showingEvents: showingEvents, onChanged: onTabChanged),
      ],
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({
    required this.community,
    required this.height,
    required this.coverHeight,
    required this.onMore,
  });

  final CommunityInfo community;
  final double height;
  final double coverHeight;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: CommunityCover(community, height: coverHeight),
          ),
          Positioned(
            left: 25,
            top: top + 12,
            child: _WhiteCircleButton(
              icon: AppIcons.back,
              label: 'Kembali',
              onTap: () => Navigator.pop(context),
            ),
          ),
          Positioned(
            right: 25,
            top: top + 12,
            child: _WhiteCircleButton(
                icon: AppIcons.dots, label: 'Lainnya', onTap: onMore),
          ),
        ],
      ),
    );
  }
}

class _WhiteCircleButton extends StatelessWidget {
  const _WhiteCircleButton(
      {required this.icon, required this.label, required this.onTap});
  final AppIcons icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Pressable(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration:
              const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: Center(child: AppIcon(icon, size: 20)),
        ),
      ),
    );
  }
}

/// Kartu putih membulat: avatar menonjol ke atas, nama, deskripsi, statistik.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.community, required this.onShare});
  final CommunityInfo community;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final c = community;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 58, 30, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.name,
                    style: AppText.figtree(24, weight: FontWeight.w700)),
                const SizedBox(height: 12),
                Text(c.description, style: AppText.figtree(14, height: 1.3)),
                const SizedBox(height: 30),
                Row(
                  children: [
                    _Stat(value: c.memberCount, label: 'MEMBERS', first: true),
                    _Stat(value: c.activityCount, label: 'ACTIVITIES'),
                    _Stat(value: c.eventCount, label: 'Events'),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            left: 30,
            top: -54,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: .12),
                      blurRadius: 14,
                      offset: const Offset(0, 4)),
                ],
              ),
              child: CommunityCircleAvatar(c, size: 92),
            ),
          ),
          Positioned(
            right: 27,
            top: 20,
            child: CircleIconButton(
              icon: AppIcons.upload,
              size: 35,
              iconSize: 16,
              borderColor: AppColors.border,
              semanticLabel: 'Share community',
              onTap: onShare,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.first = false});
  final String value;
  final String label;

  /// Kolom pertama tidak diberi garis pemisah di kiri.
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          border: first
              ? null
              : const Border(left: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          children: [
            Text(value, style: AppText.figtree(20, weight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(label,
                style: AppText.figtree(12,
                    weight: FontWeight.w300, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.showingEvents, required this.onChanged});
  final bool showingEvents;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.gap, width: 10)),
      ),
      child: Row(
        children: [
          _tab('Activity', !showingEvents, () => onChanged(false)),
          _tab('Event', showingEvents, () => onChanged(true)),
        ],
      ),
    );
  }

  Widget _tab(String label, bool selected, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            children: [
              Text(label,
                  style: AppText.figtree(16,
                      weight: selected ? FontWeight.w500 : FontWeight.w400,
                      color: selected ? AppColors.ink : AppColors.muted2)),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: selected ? 58 : 0,
                height: 2,
                color: AppColors.ink,
              ),
            ],
          ),
        ),
      );
}
