import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/features/shell/shell_provider.dart';
import 'package:mapid_apps/features/community/community_routes.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/community_search_page.dart';
import 'package:mapid_apps/features/community/new_community_page.dart';
import 'package:mapid_apps/features/community/widgets/community_avatar.dart';

class MyCommunityPage extends StatefulWidget {
  const MyCommunityPage({super.key});

  @override
  State<MyCommunityPage> createState() => _MyCommunityPageState();
}

class _MyCommunityPageState extends State<MyCommunityPage> {
  String? _openId;

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CommunityProvider>();
    final list = cp.sorted;
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(24, top + 12, 24, 12),
            child: Row(
              children: [
                CircleIconButton(
                  icon: AppIcons.back,
                  semanticLabel: 'Kembali ke Maps',
                  onTap: () =>
                      context.read<ShellProvider>().goTo(ShellTab.maps),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text('My Community',
                      style: AppText.figtree(20,
                          weight: FontWeight.w700, color: AppColors.title)),
                ),
                CircleIconButton(
                  icon: AppIcons.search,
                  size: 35,
                  iconSize: 17,
                  borderColor: AppColors.ink,
                  semanticLabel: 'Cari community',
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                          builder: (_) => const CommunitySearchPage())),
                ),
                const SizedBox(width: 14),
                Semantics(
                  button: true,
                  label: 'New Community',
                  child: Pressable(
                    onTap: () => Navigator.of(context, rootNavigator: true)
                        .push(MaterialPageRoute(
                            builder: (_) => const NewCommunityPage())),
                    child: Container(
                      width: 35,
                      height: 35,
                      decoration: const BoxDecoration(
                          color: AppColors.ink, shape: BoxShape.circle),
                      child: const Center(
                          child: AppIcon(AppIcons.plus,
                              size: 16, color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => setState(() => _openId = null),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                    24, 0, 24, 160 + MediaQuery.of(context).padding.bottom),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                    child: Text('Geser card ke kiri untuk pin community',
                        style: AppText.figtree(12, color: AppColors.muted)),
                  ),
                  for (final c in list)
                    Padding(
                      key: ValueKey(c.id),
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SwipeRow(
                        community: c,
                        open: _openId == c.id,
                        onOpenChanged: (o) =>
                            setState(() => _openId = o ? c.id : null),
                        onPin: () {
                          setState(() => _openId = null);
                          final pinned = cp.togglePin(c);
                          Toast.show(
                              context,
                              pinned
                                  ? 'Community di-pin ke atas'
                                  : 'Pin dilepas');
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu community yang bisa digeser ke kiri untuk menampilkan tombol Pin.
class _SwipeRow extends StatefulWidget {
  const _SwipeRow({
    required this.community,
    required this.open,
    required this.onOpenChanged,
    required this.onPin,
  });

  final CommunityInfo community;
  final bool open;
  final ValueChanged<bool> onOpenChanged;
  final VoidCallback onPin;

  @override
  State<_SwipeRow> createState() => _SwipeRowState();
}

class _SwipeRowState extends State<_SwipeRow> {
  static const _w = 82.0;
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final c = widget.community;
    final pinned = c.pinnedAt != null;
    final dx = _drag ?? (widget.open ? -_w : 0.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        color: const Color(0xFFCFCFCF),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: _w,
              child: GestureDetector(
                onTap: widget.onPin,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AppIcon(AppIcons.pinTilt, size: 22),
                    const SizedBox(height: 6),
                    Text(pinned ? 'Unpin' : 'Pin',
                        style: AppText.figtree(12, weight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            GestureDetector(
              onHorizontalDragStart: (_) =>
                  setState(() => _drag = widget.open ? -_w : 0),
              onHorizontalDragUpdate: (d) => setState(
                  () => _drag = ((_drag ?? 0) + d.delta.dx).clamp(-_w - 20, 0)),
              onHorizontalDragEnd: (d) {
                final open =
                    (_drag ?? 0) < -_w / 2 || (d.primaryVelocity ?? 0) < -400;
                setState(() => _drag = null);
                widget.onOpenChanged(open);
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: _drag == null ? 250 : 0),
                curve: Curves.easeOutCubic,
                transform: Matrix4.translationValues(dx, 0, 0),
                height: 84,
                padding: const EdgeInsets.only(left: 14, right: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: pinned ? AppColors.ink : AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => widget.open
                            ? widget.onOpenChanged(false)
                            : openCommunity(context, c),
                        child: Row(
                          children: [
                            CommunityCircleAvatar(c),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (pinned) ...[
                                        const AppIcon(AppIcons.pinSolid,
                                            size: 14),
                                        const SizedBox(width: 4),
                                      ],
                                      Flexible(
                                        child: Text(c.name.toUpperCase(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppText.figtree(14,
                                                weight: FontWeight.w700)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text.rich(
                                      TextSpan(
                                        style: AppText.figtree(12,
                                            weight: FontWeight.w300),
                                        children: [
                                          TextSpan(
                                              text: c.memberCount,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700)),
                                          const TextSpan(text: ' Members • '),
                                          TextSpan(
                                              text: c.activityCount,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700)),
                                          const TextSpan(text: ' Activity'),
                                        ],
                                      ),
                                      maxLines: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _ViewChatButton(
                      unread: c.unread,
                      onTap: () => openChat(context, c),
                    ),
                    GestureDetector(
                      onTap: () => openCommunity(context, c),
                      child: const SizedBox(
                        width: 30,
                        height: 40,
                        child: Center(
                            child: AppIcon(AppIcons.chevronRight, size: 18)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewChatButton extends StatelessWidget {
  const _ViewChatButton({required this.unread, required this.onTap});
  final int unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE3E3E3)),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppIcon(AppIcons.chats, size: 13),
                const SizedBox(width: 4),
                Text('View Chat', style: AppText.figtree(11)),
              ],
            ),
          ),
          if (unread > 0)
            Positioned(
              right: -2,
              top: -11,
              child: Container(
                constraints: const BoxConstraints(minWidth: 20),
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text('$unread',
                    style: AppText.figtree(10,
                        weight: FontWeight.w700, color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }
}
