import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/features/community/community_actions.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/community_routes.dart';
import 'package:mapid_apps/features/community/widgets/comm_post_card.dart';
import 'package:mapid_apps/features/community/widgets/community_bottom_bar.dart';
import 'package:mapid_apps/features/community/widgets/community_event_card.dart';
import 'package:mapid_apps/features/community/widgets/community_header.dart';
import 'package:mapid_apps/features/event/event_provider.dart';
import 'package:mapid_apps/features/event/event_routes.dart';
import 'package:mapid_apps/features/maps/maps_provider.dart';
import 'package:mapid_apps/features/shell/shell_provider.dart';

/// Halaman sebuah community: header, lalu daftar Activity atau Event.
class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key, required this.id});

  /// [CommunityInfo.id] yang ditampilkan.
  final String id;

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  /// Lama simulasi memuat data dari server.
  static const _fakeLoadTime = Duration(milliseconds: 550);

  final _scroll = ScrollController();
  bool _showingEvents = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    await Future.delayed(_fakeLoadTime);
    if (mounted) setState(() => _loading = false);
  }

  void _selectTab(bool events) {
    if (events == _showingEvents) return;
    setState(() => _showingEvents = events);
    _load();
  }

  void _scrollToTopOfActivities() {
    _selectTab(false);
    _scroll.animateTo(0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic);
  }

  /// Kembali ke shell dan buka tab Maps dengan filter Connected Future.
  void _openMaps() {
    context.read<MapsProvider>().select('cf');
    context.read<ShellProvider>().goTo(ShellTab.maps);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final community = context.watch<CommunityProvider>().byId(widget.id);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverToBoxAdapter(
                child: CommunityHeader(
                  community: community,
                  showingEvents: _showingEvents,
                  onTabChanged: _selectTab,
                  onMore: () => openCommunityDetail(context, community),
                  onShare: () => shareCommunity(context, community),
                ),
              ),
              ..._buildBody(community),
              // Ruang kosong agar konten terakhir tidak tertutup bar bawah.
              SliverToBoxAdapter(
                child: Container(height: 110 + bottom, color: AppColors.gap),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CommunityBottomBar(
              onHome: _scrollToTopOfActivities,
              onMaps: _openMaps,
              onCreateActivity: () => openCreateActivity(context, community),
              onInsight: () => openCommunityInsight(context, community),
              onChat: () => openChat(context, community),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBody(CommunityInfo c) {
    if (_loading) return const [SliverToBoxAdapter(child: FeedSkeleton())];
    return _showingEvents ? _buildEvents(c) : _buildActivities(c);
  }

  List<Widget> _buildActivities(CommunityInfo c) {
    if (c.posts.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: EmptyState(
            title: 'No Activities Yet',
            message:
                'Belum ada activity di ${c.name}. Jadilah yang pertama membagikan activity!',
            imageSize: 220,
            margin: const EdgeInsets.all(18),
            action: PrimaryButton(
              label: 'Create Activity',
              onTap: () => openCreateActivity(context, c),
            ),
          ),
        ),
      ];
    }
    return [
      SliverList.separated(
        itemCount: c.posts.length,
        separatorBuilder: (_, __) =>
            Container(height: 10, color: AppColors.gap),
        itemBuilder: (_, i) => CommPostCard(post: c.posts[i]),
      ),
      SliverToBoxAdapter(
        child: Container(
          color: AppColors.gap,
          padding: const EdgeInsets.only(top: 22),
          child: Text('Kamu sudah melihat semua activity',
              textAlign: TextAlign.center,
              style: AppText.figtree(13, color: AppColors.muted)),
        ),
      ),
    ];
  }

  List<Widget> _buildEvents(CommunityInfo c) {
    if (c.events.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: EmptyState(
            title: 'Belum Ada Event',
            message:
                '${c.name} belum punya event. Event yang dibuat admin akan muncul di sini.',
            imageSize: 220,
            margin: const EdgeInsets.all(18),
          ),
        ),
      ];
    }
    return [
      SliverToBoxAdapter(
        child: Container(
          color: AppColors.gap,
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
          child: Column(
            children: [
              for (final event in c.events)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: CommunityEventCard(
                    event: event,
                    onTap: () => openEventDetail(
                      context,
                      context.read<EventProvider>().resolve(
                          title: event.title,
                          image: event.image,
                          date: event.date,
                          status: event.status,
                          people: event.people),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ];
  }
}
