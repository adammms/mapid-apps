import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/event_data.dart';
import 'package:mapid_apps/features/activity/activity_routes.dart';
import 'package:mapid_apps/features/event/event_provider.dart';
import 'package:mapid_apps/features/event/sheets/calendar_menu.dart';
import 'package:mapid_apps/features/event/sheets/qr_ticket_sheet.dart';
import 'package:mapid_apps/features/event/widgets/event_bottom_bar.dart';
import 'package:mapid_apps/features/event/widgets/event_facts.dart';
import 'package:mapid_apps/features/event/widgets/event_hero.dart';
import 'package:mapid_apps/features/event/widgets/joined_banner.dart';
import 'package:mapid_apps/shared/activity/activity.dart';
import 'package:mapid_apps/shared/event/event_widgets.dart';
import 'package:mapid_apps/shared/sheets/share_dialog.dart';

/// Detail Event. Satu halaman untuk dua kondisi:
/// - belum join: info event + tombol "Join"
/// - sudah join: banner "Yeay, kamu ikut!", tombol lokasi & QR Code,
///   tombol kalender, dan "Cancel Join"
class EventDetailPage extends StatefulWidget {
  const EventDetailPage({
    super.key,
    required this.eventId,
    this.showQrOnOpen = false,
  });

  /// [EventInfo.id] yang ditampilkan (diambil dari [EventProvider]).
  final String eventId;

  /// Langsung buka sheet QR Code setelah halaman tampil.
  final bool showQrOnOpen;

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  /// Tinggi poster; sheet putih mulai menutupinya 40px sebelum ujung.
  static const _heroHeight = 430.0;
  static const _sheetOverlap = 40.0;

  late final EventProvider _events = context.read<EventProvider>();
  EventInfo get _event => _events.byId(widget.eventId);

  @override
  void initState() {
    super.initState();
    if (widget.showQrOnOpen && _event.joined) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => showQrTicketSheet(context, _event));
    }
  }

  // ---------- Aksi ----------

  void _join() {
    _events.join(_event);
    Toast.show(context, 'Kamu berhasil join event!');
  }

  Future<void> _cancelJoin() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Batalkan join?',
      message:
          'Kamu tidak akan menerima pengingat dan QR Code untuk ${_event.title}.',
      cancelLabel: 'Tidak',
      confirmLabel: 'Batalkan',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    _events.cancelJoin(_event);
    Toast.show(context, 'Join dibatalkan');
  }

  Future<void> _addToCalendar() async {
    final target = await showCalendarMenu(context);
    if (target == null || !mounted) return;
    Toast.show(
      context,
      switch (target) {
        CalendarTarget.google => 'Ditambahkan ke Google Calendar',
        CalendarTarget.icsFile => 'File .ics siap diunduh',
      },
    );
  }

  void _share() => showShareLinkDialog(
        context,
        title: 'Share Event',
        label: 'Event Link',
        link: 'https://event.mapid.app/${_event.id}',
        copiedMessage: 'Link event disalin',
      );

  void _openLocation() => openActivityLocation(context, _event.post);

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    context.watch<EventProvider>(); // rebuild saat join / batal join
    final event = _event;
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: EventBottomBar(
        joined: event.joined,
        ended: event.ended,
        onJoin: _join,
        onCancel: _cancelJoin,
      ),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              Stack(
                children: [
                  EventHero(
                    image: event.image,
                    height: _heroHeight,
                    onMapTap: _openLocation,
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: _heroHeight - _sheetOverlap),
                    child: _EventBody(
                      event: event,
                      onCalendar: _addToCalendar,
                      onLocation: _openLocation,
                      onQr: () => showQrTicketSheet(context, event),
                      onSocialChanged: _events.refresh,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Tombol atas tetap terlihat saat halaman digulir.
          Positioned(
            left: 20,
            right: 20,
            top: top + 10,
            child: Row(
              children: [
                _FloatingButton(
                  icon: AppIcons.back,
                  label: 'Kembali',
                  onTap: () => Navigator.pop(context),
                ),
                const Spacer(),
                _FloatingButton(
                    icon: AppIcons.share, label: 'Share event', onTap: _share),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol bulat putih di atas poster, dengan bayangan supaya tetap
/// terlihat di poster yang terang.
class _FloatingButton extends StatelessWidget {
  const _FloatingButton(
      {required this.icon, required this.label, required this.onTap});
  final AppIcons icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 8),
        ],
      ),
      child: CircleIconButton(
        icon: icon,
        size: 40,
        borderColor: Colors.transparent,
        semanticLabel: label,
        onTap: onTap,
      ),
    );
  }
}

/// Sheet putih berisi semua info event.
class _EventBody extends StatelessWidget {
  const _EventBody({
    required this.event,
    required this.onCalendar,
    required this.onLocation,
    required this.onQr,
    required this.onSocialChanged,
  });

  final EventInfo event;
  final VoidCallback onCalendar;
  final VoidCallback onLocation;
  final VoidCallback onQr;
  final VoidCallback onSocialChanged;

  static const _divider =
      Divider(height: 1, thickness: 1, color: AppColors.divider);

  @override
  Widget build(BuildContext context) {
    final post = event.post;
    final showJoinedExtras = event.joined && !event.ended;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      padding: const EdgeInsets.fromLTRB(30, 0, 30, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: 30),
          Row(
            children: [
              EventStatusPill(event.status),
              const Spacer(),
              if (showJoinedExtras)
                _CalendarButton(onTap: onCalendar)
              else
                const SizedBox(height: 34),
            ],
          ),
          const SizedBox(height: 16),
          Text(event.title,
              style: AppText.figtree(20, weight: FontWeight.w700)),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.muted),
                ),
                child: const Center(
                    child: AppIcon(AppIcons.navCommunity,
                        size: 12, color: AppColors.muted)),
              ),
              const SizedBox(width: 6),
              Text('${event.people} people attended',
                  style: AppText.figtree(12, color: AppColors.muted)),
            ],
          ),
          const SizedBox(height: 24),
          _divider,
          const SizedBox(height: 24),
          Text('Description',
              style: AppText.figtree(16, weight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text(event.description, style: AppText.figtree(12, height: 1.5)),
          if (showJoinedExtras) ...[
            const SizedBox(height: 22),
            const JoinedBanner(),
            const SizedBox(height: 20),
            _JoinedActions(onLocation: onLocation, onQr: onQr),
            const SizedBox(height: 24),
            _divider,
          ],
          const SizedBox(height: 24),
          EventFactTile(
              icon: AppIcons.users,
              label: 'People Attended',
              value: event.people),
          const SizedBox(height: 20),
          EventFactTile(
              icon: AppIcons.calendar, label: event.day, value: event.time),
          const SizedBox(height: 24),
          _divider,
          const SizedBox(height: 16),
          Row(
            children: [
              ReactionButton(
                selected: post.myReaction,
                onPick: (emoji) {
                  post.myReaction = post.myReaction == emoji ? null : emoji;
                  onSocialChanged();
                },
              ),
              const SizedBox(width: 16),
              CommentCountButton(
                  comments: post.comments, onChanged: onSocialChanged),
              const Spacer(),
              AttendeeStack(count: event.friendsGoing),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tombol bulat hitam dengan ikon kalender (+) di samping label status.
class _CalendarButton extends StatelessWidget {
  const _CalendarButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Tambah ke kalender',
      child: Pressable(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration:
              const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
          child: const Center(
              child:
                  AppIcon(AppIcons.calendarAdd, size: 18, color: Colors.white)),
        ),
      ),
    );
  }
}

/// "View Location" (hitam) dan "View QR Code" (outline).
class _JoinedActions extends StatelessWidget {
  const _JoinedActions({required this.onLocation, required this.onQr});
  final VoidCallback onLocation;
  final VoidCallback onQr;

  @override
  Widget build(BuildContext context) {
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          Expanded(
            flex: 225,
            child: FilledButton(
              onPressed: onLocation,
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink, shape: shape),
              child: Text('View Location',
                  style: AppText.figtree(13,
                      weight: FontWeight.w600, color: Colors.white)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 138,
            child: OutlinedButton(
              onPressed: onQr,
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                side: const BorderSide(color: AppColors.ink),
                shape: shape,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    const AppIcon(AppIcons.qrCode, size: 16),
                    const SizedBox(width: 6),
                    Text('View QR Code',
                        style: AppText.figtree(13, weight: FontWeight.w600)),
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
