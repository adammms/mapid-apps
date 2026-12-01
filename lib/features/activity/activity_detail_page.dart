import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/features/activity/activity_place.dart';
import 'package:mapid_apps/features/activity/widgets/activity_comments_preview.dart';
import 'package:mapid_apps/features/activity/widgets/static_map.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/community_routes.dart';
import 'package:mapid_apps/features/home/home_provider.dart';
import 'package:mapid_apps/features/maps/widgets/map_overlays.dart';
import 'package:mapid_apps/shared/activity/activity.dart';
import 'package:mapid_apps/shared/sheets/reactions_sheet.dart';
import 'package:mapid_apps/shared/sheets/share_dialog.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';

/// Detail sebuah activity: peta lokasi di belakang dan sheet informasi
/// yang bisa ditarik ke atas.
class ActivityDetailPage extends StatefulWidget {
  const ActivityDetailPage({super.key, required this.post});
  final Post post;

  @override
  State<ActivityDetailPage> createState() => _ActivityDetailPageState();
}

class _ActivityDetailPageState extends State<ActivityDetailPage> {
  /// Tinggi awal & maksimal sheet (fraksi tinggi layar).
  static const _sheetMin = .3;
  static const _sheetMax = .88;

  late final _place = placeForActivity(widget.post);

  /// Diganti untuk memutar ulang animasi titik lokasi.
  int _dotBounce = 0;

  /// Reaksi/komentar berubah: perbarui layar ini dan feed yang memuat post.
  void _onPostChanged() {
    setState(() {});
    context.read<HomeProvider>().refresh();
    context.read<CommunityProvider>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      body: Stack(
        children: [
          Positioned.fill(
            child: StaticMap(
              dotX: _place.x + 10,
              dotY: _place.y + 12,
              dotKey: ValueKey(_dotBounce),
            ),
          ),
          _DetailHeader(top: top),
          Positioned(
            right: 20,
            bottom: height * _sheetMin + 76,
            child: MapFab(
              icon: AppIcons.gps,
              label: 'Pusatkan',
              onTap: () => setState(() => _dotBounce++),
            ),
          ),
          Positioned(
            right: 20,
            bottom: height * _sheetMin + 16,
            child: MapFab(
              icon: AppIcons.directions,
              label: 'Petunjuk arah',
              onTap: () => Toast.show(
                  context, 'Membuka petunjuk arah ke ${_place.name}…'),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: _sheetMin,
            minChildSize: _sheetMin,
            maxChildSize: _sheetMax,
            snap: true,
            builder: (context, scroll) => _InfoSheet(
              post: widget.post,
              placeName: _place.name,
              placeInfo: '${_place.category} · ${_place.distance} dari kamu',
              scrollController: scroll,
              onChanged: _onPostChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.top});
  final double top;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(20, top + 10, 20, 14),
      child: SizedBox(
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text('Detail Activity',
                style: AppText.figtree(20, weight: FontWeight.w700)),
            Align(
              alignment: Alignment.centerLeft,
              child: CircleIconButton(
                icon: AppIcons.back,
                semanticLabel: 'Kembali',
                onTap: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Isi sheet: penulis, judul, foto, lokasi, aksi, dan komentar.
class _InfoSheet extends StatelessWidget {
  const _InfoSheet({
    required this.post,
    required this.placeName,
    required this.placeInfo,
    required this.scrollController,
    required this.onChanged,
  });

  final Post post;
  final String placeName;
  final String placeInfo;
  final ScrollController scrollController;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final community = context.read<CommunityProvider>().communityOf(post);
    final total = post.reactionCount;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: .08),
              blurRadius: 24,
              offset: const Offset(0, -6)),
        ],
      ),
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 30),
        children: [
          const SheetHandle(),
          const SheetTitle('Activity'),
          _AuthorRow(
            post: post,
            communityName: community?.name ?? 'Connected Future',
            onCommunityTap: community == null
                ? () => showComingSoon(context, 'Halaman community')
                : () => openCommunity(context, community),
          ),
          const SizedBox(height: 18),
          Text(post.title, style: AppText.figtree(18, weight: FontWeight.w600)),
          if (post.description.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(post.description, style: AppText.figtree(12, height: 1.4)),
          ],
          const SizedBox(height: 18),
          ActivityMediaCarousel(
            post: post,
            height: 240,
            showMapToggle: false,
            showCounter: true,
          ),
          _PlaceRow(name: placeName, info: placeInfo),
          const SizedBox(height: 20),
          Row(
            children: [
              ReactionButton(
                selected: post.myReaction,
                onPick: (emoji) {
                  post.myReaction = post.myReaction == emoji ? null : emoji;
                  onChanged();
                },
              ),
              const SizedBox(width: 16),
              CommentCountButton(comments: post.comments, onChanged: onChanged),
              const Spacer(),
              Pressable(
                onTap: () => showShareDialog(context, post),
                child: const AppIcon(AppIcons.share),
              ),
            ],
          ),
          if (total > 0)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: KudosRow(
                boldPrefix: post.myReaction != null ? 'You' : null,
                text: post.myReaction != null
                    ? '${total > 1 ? ' and ${total - 1} people' : ''} reaction this'
                    : 'Monalisa and ${total - 1} people reaction this',
                onTap: () => showReactionsSheet(context,
                    id: post.id,
                    breakdown: post.reactionBreakdown,
                    mine: post.myReaction),
              ),
            ),
          ActivityCommentsPreview(post: post, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _AuthorRow extends StatelessWidget {
  const _AuthorRow({
    required this.post,
    required this.communityName,
    required this.onCommunityTap,
  });

  final Post post;
  final String communityName;
  final VoidCallback onCommunityTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Avatar(post.author, size: 40),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(post.author.name,
                  style: AppText.figtree(16, weight: FontWeight.w600)),
              const SizedBox(height: 3),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('${post.date} · ',
                      style:
                          AppText.figtree(12, color: const Color(0xFF555555))),
                  GestureDetector(
                    onTap: onCommunityTap,
                    child: Text('$communityName ›',
                        style: AppText.figtree(12, weight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
        ReportMenuButton(activityTitle: post.title),
      ],
    );
  }
}

/// Kotak tempat activity berlangsung, mis. "Kupat Tahu Petis".
class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.name, required this.info});
  final String name;
  final String info;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const IconTile(AppIcon(AppIcons.pin, size: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppText.figtree(14, weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(info, style: AppText.figtree(12, color: AppColors.grey7a)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
