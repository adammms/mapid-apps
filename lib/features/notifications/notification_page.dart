import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/features/event/event_provider.dart';
import 'package:mapid_apps/features/event/event_routes.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';
import 'package:mapid_apps/features/notifications/notification_provider.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final np = context.watch<NotificationProvider>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text('Notifications',
                      style: AppText.figtree(18, weight: FontWeight.w700)),
                  Positioned(
                    left: 28,
                    child: CircleIconButton(
                      icon: AppIcons.back,
                      semanticLabel: 'Kembali',
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  Positioned(
                    right: 28,
                    child: GestureDetector(
                      onTap: () {
                        np.markAllRead();
                        Toast.show(
                            context, 'Semua notifikasi ditandai sudah dibaca');
                      },
                      child: Text('Mark as read',
                          style: AppText.figtree(13, weight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
            const _Tabs(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: KeyedSubtree(
                  key: ValueKey(np.tab),
                  child: np.tab == 'campaigns'
                      ? const _CampaignsTab()
                      : _NotifList(tab: np.tab),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context) {
    final np = context.watch<NotificationProvider>();
    return Container(
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.borderSoft))),
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          for (final t in NotificationProvider.tabs)
            GestureDetector(
              onTap: () => np.setTab(t.$1),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 3,
                      color:
                          np.tab == t.$1 ? AppColors.ink : Colors.transparent,
                    ),
                  ),
                ),
                alignment: Alignment.center,
                child: Row(
                  children: [
                    Text(
                      t.$2,
                      style: AppText.figtree(15,
                          weight: np.tab == t.$1
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: np.tab == t.$1
                              ? AppColors.ink
                              : AppColors.muted2),
                    ),
                    if (np.unreadIn(t.$1) > 0) ...[
                      const SizedBox(width: 5),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                            color: AppColors.red, shape: BoxShape.circle),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CampaignsTab extends StatefulWidget {
  const _CampaignsTab();

  @override
  State<_CampaignsTab> createState() => _CampaignsTabState();
}

class _CampaignsTabState extends State<_CampaignsTab> {
  String _filter = 'all';
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final list = NotificationProvider.campaigns
        .where((c) =>
            (_filter == 'all' || c.status == _filter) &&
            c.title.toLowerCase().contains(_q.toLowerCase()))
        .toList();

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(26, 20, 26, 14),
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              const AppIcon(AppIcons.search, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _q = v),
                  style: AppText.figtree(16),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'Search',
                    hintStyle: AppText.figtree(16, color: AppColors.muted),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 26),
            children: [
              AppFilterChip(
                label: 'Semua Tanggal',
                selected: false,
                leading: const AppIcon(AppIcons.calendar, size: 16),
                trailing: const AppIcon(AppIcons.chevronDown,
                    size: 12, color: AppColors.title),
                onTap: () => showComingSoon(context, 'Filter tanggal'),
              ),
              for (final f in [
                ('all', 'Semua'),
                ('active', 'Aktif'),
                ('soon', 'Segera Berakhir'),
              ])
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: AppFilterChip(
                    label: f.$2,
                    selected: _filter == f.$1,
                    onTap: () => setState(() => _filter = f.$1),
                  ),
                ),
            ],
          ),
        ),
        if (list.isEmpty)
          const EmptyState(
            title: 'Belum Ada Campaign',
            message: 'Coba ubah filter atau kata kunci pencarian.',
            imageSize: 220,
          )
        else
          for (final c in list)
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 18, 26, 8),
              child: _CampaignCard(c),
            ),
      ],
    );
  }
}

class _CampaignCard extends StatelessWidget {
  const _CampaignCard(this.c);
  final Campaign c;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(AppAssets.image(c.image),
              height: 164, width: double.infinity, fit: BoxFit.cover),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 22, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.title,
                    style: AppText.figtree(20, weight: FontWeight.w600)),
                const SizedBox(height: 12),
                Text(c.desc,
                    style: AppText.figtree(13,
                        color: AppColors.muted2, height: 1.4)),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(c.time,
                          style: AppText.figtree(12, color: AppColors.muted2)),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          showComingSoon(context, 'Campaign ${c.title}'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        side: const BorderSide(color: AppColors.border),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        minimumSize: const Size(0, 36),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('View detail',
                              style:
                                  AppText.figtree(13, weight: FontWeight.w600)),
                          const SizedBox(width: 6),
                          const AppIcon(AppIcons.arrowRight, size: 14),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotifList extends StatelessWidget {
  const _NotifList({required this.tab});
  final String tab;

  @override
  Widget build(BuildContext context) {
    final np = context.watch<NotificationProvider>();
    final list = np.items[tab] ?? const [];
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 40),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final n = list[i];
        return Material(
          color: n.unread ? AppColors.surface : Colors.white,
          child: InkWell(
            onTap: () {
              np.markRead(n);
              final eventId = n.eventId;
              if (eventId == null) {
                showComingSoon(context, 'Detail notifikasi');
                return;
              }
              openEventDetail(
                  context, context.read<EventProvider>().byId(eventId),
                  showQr: n.opensQr);
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Avatar(n.person, size: 56),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.ink,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: n.badgeEmoji != null
                              ? Text(n.badgeEmoji!,
                                  style: const TextStyle(fontSize: 11))
                              : AppIcon(n.badge!,
                                  size: 12, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            style: AppText.figtree(14, height: 1.4),
                            children: [
                              for (final s in n.spans)
                                TextSpan(
                                  text: s.$1,
                                  style: s.$2
                                      ? const TextStyle(
                                          fontWeight: FontWeight.w600)
                                      : null,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(n.time,
                            style: AppText.figtree(12, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(AppAssets.image(n.thumb),
                        width: 50, height: 50, fit: BoxFit.cover),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
