import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/event_data.dart';
import 'package:mapid_apps/data/maps_data.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/features/activity/activity_routes.dart';
import 'package:mapid_apps/features/event/event_provider.dart';
import 'package:mapid_apps/features/event/event_routes.dart';
import 'package:mapid_apps/shared/activity/activity.dart';
import 'package:mapid_apps/shared/event/event_widgets.dart';
import 'package:mapid_apps/shared/sheets/share_dialog.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';

/// Membuka sheet detail untuk pin / kartu di peta: sheet Activity atau
/// sheet Event, tergantung [MapCard.kind].
Future<void> showMapItemSheet(
    BuildContext context, MapCard card, MapCommunity community) {
  return showAppSheet(
    context,
    builder: (_) => card.kind == MapItemKind.activity
        ? _ActivitySheet(card: card, community: community)
        : _EventSheet(card: card),
  );
}

/// Membuat [Post] sementara dari kartu peta supaya bisa dipakai komponen
/// reaksi, komentar, dan share.
Post _postFromCard(MapCard card, String author, int commentCount) => Post(
      id: 'map-${card.title}',
      author: Person(name: author, username: author.toLowerCase()),
      date: card.date,
      title: card.title,
      baseReactions: 0,
      reactionBreakdown: const {},
      comments: DummyData.seedComments(commentCount, 1),
    );

/// Reaksi, jumlah komentar, dan share untuk sebuah [post].
class _SocialActions extends StatefulWidget {
  const _SocialActions({required this.post});
  final Post post;

  @override
  State<_SocialActions> createState() => _SocialActionsState();
}

class _SocialActionsState extends State<_SocialActions> {
  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ReactionButton(
          selected: post.myReaction,
          onPick: (emoji) => setState(
              () => post.myReaction = post.myReaction == emoji ? null : emoji),
        ),
        const SizedBox(width: 14),
        CommentCountButton(
          comments: post.comments,
          onChanged: () => setState(() {}),
        ),
        const SizedBox(width: 14),
        Pressable(
          onTap: () => showShareDialog(context, post),
          child: const AppIcon(AppIcons.share),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Activity
// ---------------------------------------------------------------------------

class _ActivitySheet extends StatefulWidget {
  const _ActivitySheet({required this.card, required this.community});
  final MapCard card;
  final MapCommunity community;

  @override
  State<_ActivitySheet> createState() => _ActivitySheetState();
}

class _ActivitySheetState extends State<_ActivitySheet> {
  late final String _author = widget.community.stories.first.name;
  late final Post _post = _postFromCard(widget.card, _author, 5);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          const Center(child: SheetTitle('Activity')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: _AuthorRow(
              author: _author,
              date: widget.card.date,
              communityName: widget.community.name,
            ),
          ),
          GestureDetector(
            onTap: () => openActivityDetail(context, _post),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.card.title,
                      style: AppText.figtree(18, weight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Text('Jalan-jalan sore sambil cari spot baru',
                      style: AppText.figtree(12)),
                  const SizedBox(height: 18),
                  _MapWithThumbnail(image: widget.card.image),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
            child: _SocialActions(post: _post),
          ),
        ],
      ),
    );
  }
}

class _AuthorRow extends StatelessWidget {
  const _AuthorRow({
    required this.author,
    required this.date,
    required this.communityName,
  });

  final String author;
  final String date;
  final String communityName;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Avatar(
          Person(
            name: author,
            username: author,
            gradient: const [Color(0xFF22C55E), Color(0xFF0F7A3A)],
          ),
          size: 40,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(author, style: AppText.figtree(16, weight: FontWeight.w600)),
              const SizedBox(height: 3),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('$date · 10:40 ',
                      style:
                          AppText.figtree(12, color: const Color(0xFF555555))),
                  GestureDetector(
                    onTap: () => showComingSoon(context, 'Halaman community'),
                    child: Text('$communityName ›',
                        style: AppText.figtree(12, weight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const AppIcon(AppIcons.dots),
      ],
    );
  }
}

/// Peta lokasi dengan foto kecil activity di pojok kanan bawah.
class _MapWithThumbnail extends StatelessWidget {
  const _MapWithThumbnail({required this.image});
  final String image;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 216,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(AppAssets.image('map'), fit: BoxFit.cover),
            Positioned(
              right: 10,
              bottom: 10,
              child: Container(
                width: 62,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Image.asset(AppAssets.image(image), fit: BoxFit.cover),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Event
// ---------------------------------------------------------------------------

class _EventSheet extends StatefulWidget {
  const _EventSheet({required this.card});
  final MapCard card;

  @override
  State<_EventSheet> createState() => _EventSheetState();
}

class _EventSheetState extends State<_EventSheet> {
  /// Gambar pin kecil di peta diganti poster saat ditampilkan besar.
  static const _usesPoster = ['c_bldg', 'p_bldg', 'p_food', 'c_food'];

  String get _image =>
      _usesPoster.contains(widget.card.image) ? 'poster' : widget.card.image;

  /// Event yang sama dengan halaman Detail Event (status join ikut sinkron).
  late final EventInfo _event = context
      .read<EventProvider>()
      .resolve(title: widget.card.title, image: _image, date: widget.card.date);

  /// Join lalu langsung buka Detail Event versi "sudah join", seperti
  /// prototype. Bila sudah join, tombol ini membatalkan.
  void _toggleJoin() {
    final events = context.read<EventProvider>();
    if (_event.joined) {
      events.cancelJoin(_event);
      Toast.show(context, 'Join dibatalkan');
      return;
    }
    events.join(_event);
    Toast.show(context, 'Kamu berhasil join event!');
    openEventDetail(context, _event);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<EventProvider>(); // perbarui tombol saat status join berubah
    final card = widget.card;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        children: [
          const SheetHandle(),
          const SheetTitle('Events'),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderSoft),
              borderRadius: BorderRadius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EventCover(image: _image, status: 'UPCOMING'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(card.title,
                          style: AppText.figtree(18, weight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      const EventInfoRow(
                          icon: AppIcons.users, text: '100+ People Attended'),
                      const SizedBox(height: 8),
                      EventInfoRow(
                          icon: AppIcons.calendar,
                          text: '${card.date} · 08:00 AM'),
                      const SizedBox(height: 18),
                      _JoinButton(joined: _event.joined, onTap: _toggleJoin),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: AppColors.borderSoft),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _SocialActions(post: _event.post),
                          const Spacer(),
                          OutlinePillButton(
                            label: 'View detail',
                            showArrow: true,
                            onTap: () => openEventDetail(context, _event),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JoinButton extends StatelessWidget {
  const _JoinButton({required this.joined, required this.onTap});
  final bool joined;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: joined
          ? SizedBox(
              key: const ValueKey('joined'),
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  side: const BorderSide(color: AppColors.ink),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: Text('Joined ✓  ·  Batalkan',
                    style: AppText.figtree(15, weight: FontWeight.w700)),
              ),
            )
          : PrimaryButton(
              key: const ValueKey('join'),
              label: 'Join Event',
              height: 46,
              onTap: onTap,
            ),
    );
  }
}
