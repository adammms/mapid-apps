import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/maps_data.dart';

final _softShadow = [
  BoxShadow(
      color: Colors.black.withValues(alpha: .08),
      blurRadius: 12,
      offset: const Offset(0, 2)),
];

/// Bar pencarian peta + tombol notifikasi.
class MapSearchBar extends StatelessWidget {
  const MapSearchBar({super.key, required this.onSearch, required this.onBell});
  final VoidCallback onSearch;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: 'Cari di peta',
            child: GestureDetector(
              onTap: onSearch,
              child: Container(
                height: 53,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(27),
                  boxShadow: _softShadow,
                ),
                child: Row(
                  children: [
                    const AppIcon(AppIcons.search,
                        size: 20, color: AppColors.muted),
                    const SizedBox(width: 10),
                    Text('Search',
                        style: AppText.figtree(16, color: AppColors.muted2)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          button: true,
          label: 'Notifikasi',
          child: Pressable(
            onTap: onBell,
            child: Container(
              width: 53,
              height: 53,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: _softShadow,
              ),
              child: const Center(
                  child:
                      AppIcon(AppIcons.bell, size: 22, color: AppColors.muted)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Pil story di atas peta, dengan border gradien biru → hijau.
class StoryPill extends StatelessWidget {
  const StoryPill(
      {super.key,
      required this.story,
      required this.seen,
      required this.onTap});
  final Story story;
  final bool seen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 44,
        constraints: const BoxConstraints(maxWidth: 156),
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          gradient: seen
              ? const LinearGradient(
                  colors: [Color(0xFFD4D4D4), Color(0xFFD4D4D4)])
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF5E94C9),
                    Color(0xFF4F84BB),
                    Color(0xFF83AC56)
                  ],
                  stops: [0, .55, 1],
                ),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .1),
                blurRadius: 13,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.only(left: 6.5, right: 8.5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(50),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipOval(
                child: Image.asset(AppAssets.image(story.avatar),
                    width: 30, height: 30, fit: BoxFit.cover),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(story.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.figtree(12,
                        weight: FontWeight.w600,
                        color: Colors.black,
                        height: 16 / 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol bulat hitam melayang (layer, tambah, GPS).
class MapFab extends StatelessWidget {
  const MapFab(
      {super.key,
      required this.icon,
      required this.onTap,
      required this.label});
  final AppIcons icon;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Pressable(
        onTap: onTap,
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.ink,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: .25),
                  blurRadius: 12,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Center(
              child: AppIcon(icon,
                  size: icon == AppIcons.plus ? 22 : 24, color: Colors.white)),
        ),
      ),
    );
  }
}

/// Chip hitam "Community Filter".
class CommunityFilterChip extends StatelessWidget {
  const CommunityFilterChip(
      {super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 44,
        constraints: const BoxConstraints(maxWidth: 240),
        padding: const EdgeInsets.only(left: 12, right: 18),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppIcon(AppIcons.sort, size: 20, color: Colors.white),
            const SizedBox(width: 10),
            Flexible(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(label,
                    key: ValueKey(label),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.figtree(13,
                        weight: FontWeight.w600, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu activity / event di bagian bawah peta.
class MapItemCard extends StatelessWidget {
  const MapItemCard({super.key, required this.card, required this.onTap});
  final MapCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isEvent = card.kind == MapItemKind.event;
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 275,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .12),
                blurRadius: 14,
                offset: const Offset(0, 4)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Container(
                width: 6,
                color: isEvent
                    ? const Color(0xFFF97316)
                    : const Color(0xFF3D7FC4)),
            const SizedBox(width: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(AppAssets.image(card.image),
                  width: 52, height: 52, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.figtree(16, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('${isEvent ? 'Event' : 'Activity'} · ${card.date}',
                      style: AppText.figtree(12, color: AppColors.muted)),
                ],
              ),
            ),
            const SizedBox(width: 14),
          ],
        ),
      ),
    );
  }
}
