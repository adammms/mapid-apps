import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/community_routes.dart';
import 'package:mapid_apps/features/notifications/notification_page.dart';
import 'package:mapid_apps/features/search/search_page.dart';
import 'package:mapid_apps/features/home/home_provider.dart';
import 'package:mapid_apps/features/home/widgets/post_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.scrollController});

  final ScrollController scrollController;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _scrolled = false;

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    final c = home.current;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _Header(community: c, elevated: _scrolled),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                final s = n.metrics.pixels > 4;
                if (s != _scrolled) setState(() => _scrolled = s);
                return false;
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOut,
                child: ListView(
                  key: ValueKey(c.key),
                  controller: widget.scrollController,
                  padding: EdgeInsets.zero,
                  children: [
                    if (c.meta != null) _CommunityInfo(community: c),
                    for (var i = 0; i < c.posts.length; i++) ...[
                      if (i > 0) Container(height: 10, color: AppColors.gap),
                      PostCard(post: c.posts[i]),
                    ],
                    if (c.canJoin) _JoinButton(community: c),
                    // Ruang untuk navbar melayang.
                    SizedBox(
                        height:
                            150 + MediaQuery.of(context).padding.bottom / 2),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.community, required this.elevated});

  final Community community;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: top + 56,
      padding: EdgeInsets.fromLTRB(25, top, 25, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: elevated
            ? [
                BoxShadow(
                    color: Colors.black.withValues(alpha: .06),
                    blurRadius: 12,
                    offset: const Offset(0, 4))
              ]
            : const [],
      ),
      alignment: Alignment.bottomCenter,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: _CommunityPicker(current: community),
            ),
          ),
          CircleIconButton(
            icon: AppIcons.search,
            semanticLabel: 'Cari',
            onTap: () => Navigator.of(context).push(_fade(const SearchPage())),
          ),
          const SizedBox(width: 15),
          CircleIconButton(
            icon: AppIcons.bell,
            semanticLabel: 'Notifikasi',
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationPage())),
          ),
        ],
      ),
    );
  }

  static Route _fade(Widget page) => PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
      );
}

class _CommunityPicker extends StatelessWidget {
  const _CommunityPicker({required this.current});
  final Community current;

  @override
  Widget build(BuildContext context) {
    final home = context.read<HomeProvider>();
    return AnchoredPopup(
      targetAnchor: Alignment.bottomLeft,
      followerAnchor: Alignment.topLeft,
      offset: const Offset(100, 10),
      builder: (_, toggle) => GestureDetector(
        onTap: toggle,
        behavior: HitTestBehavior.opaque,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                current.name,
                overflow: TextOverflow.ellipsis,
                style: AppText.figtree(20,
                    weight: FontWeight.w700,
                    color: AppColors.title,
                    height: 23 / 20),
              ),
            ),
            const SizedBox(width: 5),
            const AppIcon(AppIcons.chevronDown,
                size: 12, color: AppColors.title),
          ],
        ),
      ),
      popupBuilder: (_, hide) => Material(
        color: Colors.white,
        elevation: 10,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: 184,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select Community',
                    style: AppText.figtree(12,
                        weight: FontWeight.w500, color: AppColors.muted2)),
                const SizedBox(height: 6),
                for (final c in home.communities)
                  InkWell(
                    onTap: () {
                      hide();
                      home.selectCommunity(c.key);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: c.key == current.key
                                  ? AppColors.ink
                                  : Colors.transparent,
                              border: Border.all(
                                  color: c.key == current.key
                                      ? AppColors.ink
                                      : AppColors.muted),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(c.name,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.figtree(13,
                                    weight: FontWeight.w500)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CommunityInfo extends StatelessWidget {
  const _CommunityInfo({required this.community});
  final Community community;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CommunityAvatar(
              initials: community.initials, gradient: community.gradient),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(community.name,
                    style: AppText.figtree(16, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(community.meta!,
                    style: AppText.openSans(12, color: AppColors.grey7a)),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => openCommunity(
                context, context.read<CommunityProvider>().byId(community.key)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.ink,
              side: const BorderSide(color: AppColors.ink),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(0, 34),
              shape: const StadiumBorder(),
              textStyle: AppText.figtree(12, weight: FontWeight.w600),
            ),
            child: const Text('Lihat community'),
          ),
        ],
      ),
    );
  }
}

class _JoinButton extends StatelessWidget {
  const _JoinButton({required this.community});
  final Community community;

  @override
  Widget build(BuildContext context) {
    final pending = community.joinPending;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 54,
            width: double.infinity,
            decoration: BoxDecoration(
              color: pending ? Colors.white : AppColors.ink,
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: pending ? AppColors.red : AppColors.ink),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  context.read<HomeProvider>().toggleJoin();
                  Toast.show(
                      context,
                      pending
                          ? 'Permintaan join dibatalkan'
                          : 'Permintaan join terkirim');
                },
                child: Center(
                  child: Text(
                    pending ? 'Cancel Join Group' : 'Join Group',
                    style: AppText.figtree(pending ? 15 : 16,
                        weight: FontWeight.w700,
                        color: pending ? AppColors.red : Colors.white),
                  ),
                ),
              ),
            ),
          ),
          if (pending)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Menunggu persetujuan admin',
                  style: AppText.figtree(12, color: AppColors.muted)),
            ),
        ],
      ),
    );
  }
}
