import 'package:flutter/material.dart';

import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/event_data.dart';
import 'package:mapid_apps/data/models.dart';

class NotificationItem {
  NotificationItem({
    required this.person,
    required this.badge,
    required this.spans,
    required this.time,
    required this.thumb,
    this.unread = false,
    this.badgeEmoji,
    this.eventId,
    this.opensQr = false,
  });

  final Person person;
  final AppIcons? badge;
  final String? badgeEmoji;

  /// Potongan teks; `(teks, tebal?)`.
  final List<(String, bool)> spans;
  final String time;
  final String thumb;
  bool unread;

  /// Bila diisi, notifikasi membuka Detail Event dengan id ini
  /// (lihat konstanta di [EventData]).
  final String? eventId;

  /// Langsung buka QR Code tiket (notifikasi pengingat check-in).
  final bool opensQr;
}

class Campaign {
  const Campaign(this.image, this.title, this.desc, this.time, this.status);
  final String image;
  final String title;
  final String desc;
  final String time;

  /// 'active' atau 'soon'
  final String status;
}

/// State notifikasi: daftar per tab, status sudah/belum dibaca.
class NotificationProvider extends ChangeNotifier {
  static const tabs = [
    ('campaigns', 'Campaigns'),
    ('activity', 'Activity'),
    ('events', 'Events'),
    ('community', 'Community'),
    ('mission', 'Mission'),
  ];

  String tab = 'campaigns';

  void setTab(String t) {
    tab = t;
    notifyListeners();
  }

  static const campaigns = [
    Campaign(
        'camp1',
        'PawPin Challenge',
        'Temukan anabul disekitarmu, dan bagikan ceritanya!',
        '17 jam lalu',
        'soon'),
    Campaign(
        'camp2',
        'Hunting Spot Hiburan',
        'Petakan lokasi hiburan dan kesenian khas Indonesia.',
        '15 jam lalu',
        'active'),
    Campaign(
        'camp3',
        'Day 2 MAPID Catalyst',
        'Sharing your Activity MAPID Catalyst 2026 Experience on MAPID Apps & win rewards.',
        '15 jam lalu',
        'active'),
  ];

  static const _nurul = Person(
      name: 'Nurul',
      username: 'nurul',
      gradient: [Color(0xFF9C27B0), Color(0xFF4A0072)]);
  static const _bagas = Person(
      name: 'Bagas Setya',
      username: 'bagassetya',
      gradient: [Color(0xFF0B3FCF), Color(0xFF061F6B)]);
  static const _isnaini = Person(
      name: 'Isnaini',
      username: 'isnaini',
      gradient: [Color(0xFFD97706), Color(0xFF7C3F00)]);
  static const _babeh = Person(
      name: 'Babeh',
      username: 'babeh',
      gradient: [Color(0xFF16A34A), Color(0xFF0B3D2E)]);
  static const _sarah = Person(
      name: 'Sarah',
      username: 'sarah',
      gradient: [Color(0xFFF59E8B), Color(0xFFB4533C)]);
  static const _fidi = Person(
      name: 'Fidi Anggraini',
      username: 'fidianggraini',
      gradient: [Color(0xFF0C8F8F), Color(0xFF064848)]);

  final Map<String, List<NotificationItem>> items = {
    'activity': [
      NotificationItem(
          person: _nurul,
          badge: null,
          badgeEmoji: '👍',
          spans: [('Nurul', true), (' has reaction your activity', false)],
          time: '3 minutes ago',
          thumb: 'poster',
          unread: true),
      NotificationItem(
          person: _bagas,
          badge: AppIcons.reply,
          spans: [
            ('Bagas Setya', true),
            ('  mentioned you in a comment:\n', false),
            ('@adammmm atur waktu', true)
          ],
          time: '5 hours ago',
          thumb: 'poster',
          unread: true),
      NotificationItem(
          person: _bagas,
          badge: AppIcons.note,
          spans: [
            ('Bagas Setya', true),
            (' has commented your activity:\n', false),
            ('Fotosintesis🍀', true)
          ],
          time: '5 hours ago',
          thumb: 's_mug'),
      NotificationItem(
          person: _isnaini,
          badge: null,
          badgeEmoji: '😂',
          spans: [('Isnaini', true), (' has reaction your comment', false)],
          time: '13 hours ago',
          thumb: 's_mug'),
      NotificationItem(
          person: _babeh,
          badge: AppIcons.note,
          spans: [
            ('Babeh', true),
            (' has commented your activity:\n', false),
            ('Healthy banget orangnya🍀', true)
          ],
          time: '1 day ago',
          thumb: 's_mug'),
      NotificationItem(
          person: _sarah,
          badge: null,
          badgeEmoji: '🔥',
          spans: [('Sarah', true), (' has reaction your activity', false)],
          time: '2 day ago',
          thumb: 'poster'),
      NotificationItem(
          person: _fidi,
          badge: AppIcons.reply,
          spans: [
            ('Fidi Anggraini', true),
            ('  mentioned you in a comment:\n', false),
            ('@adammmm mo ikuttt', true)
          ],
          time: '5 hours ago',
          thumb: 'poster'),
    ],
    'events': [
      NotificationItem(
          person: DummyData.p(3),
          badge: AppIcons.calendar,
          spans: [
            ('Anniversary - PARUNG GARIS KERAS', true),
            (' dimulai besok pukul 08.00', false)
          ],
          time: '1 jam lalu',
          thumb: 'poster',
          unread: true,
          eventId: EventData.anniversaryId),
      NotificationItem(
          person: DummyData.p(15),
          badge: AppIcons.calendar,
          spans: [
            ('Kamu berhasil join event ', false),
            ('Bazaar Barang Antik Menggelitik', true)
          ],
          time: '3 jam lalu',
          thumb: 'poster',
          unread: true,
          eventId: EventData.bazaarId),
      NotificationItem(
          person: DummyData.p(1),
          badge: AppIcons.calendar,
          spans: [
            ('Jangan lupa ', false),
            ('check-in', true),
            (' dengan QR Code saat tiba di lokasi event', false)
          ],
          time: '1 hari lalu',
          thumb: 'poster',
          eventId: EventData.anniversaryId,
          opensQr: true),
      NotificationItem(
          person: DummyData.p(4),
          badge: AppIcons.calendar,
          spans: [
            ('Event baru di MAPID Space: ', false),
            ('Kopdar MAPID Space · Desember', true)
          ],
          time: '2 hari lalu',
          thumb: 'poster',
          eventId: EventData.kopdarId),
    ],
    'community': [
      NotificationItem(
          person: DummyData.p(0),
          badge: AppIcons.users,
          spans: [
            ('Carl Johnson', true),
            (' menyetujui permintaan join kamu di ', false),
            ('PasteRun', true)
          ],
          time: '20 menit lalu',
          thumb: 'map',
          unread: true),
      NotificationItem(
          person: DummyData.p(1),
          badge: AppIcons.users,
          spans: [
            ('Sherlina', true),
            (' menambahkan kamu ke ', false),
            ('MAPID APPS Team', true)
          ],
          time: '2 jam lalu',
          thumb: 'map',
          unread: true),
      NotificationItem(
          person: DummyData.p(11),
          badge: AppIcons.chat,
          spans: [('10 pesan baru', true), (' di grup PasteuRun', false)],
          time: '5 jam lalu',
          thumb: 'map'),
      NotificationItem(
          person: DummyData.p(2),
          badge: AppIcons.users,
          spans: [
            ('PasteRun', true),
            (' punya 5 activity baru minggu ini', false)
          ],
          time: '1 hari lalu',
          thumb: 'map'),
    ],
    'mission': [
      NotificationItem(
          person: DummyData.p(15),
          badge: AppIcons.flag,
          spans: [
            ('Progress mission ', false),
            ('Menu Go!', true),
            (' kamu sekarang 2/50', false)
          ],
          time: '30 menit lalu',
          thumb: 'camp2',
          unread: true),
      NotificationItem(
          person: DummyData.p(13),
          badge: AppIcons.money,
          spans: [
            ('Survey kamu sudah diverifikasi. Reward ', false),
            ('Rp 25.000', true),
            (' siap dicairkan', false)
          ],
          time: '4 jam lalu',
          thumb: 'camp2',
          unread: true),
      NotificationItem(
          person: DummyData.p(14),
          badge: AppIcons.flag,
          spans: [
            ('Mission baru di sekitarmu: ', false),
            ('Hunting Spot Hiburan', true)
          ],
          time: '1 hari lalu',
          thumb: 'camp2'),
      NotificationItem(
          person: DummyData.p(5),
          badge: AppIcons.money,
          spans: [
            ('Disbursement ', false),
            ('Rp 50.000', true),
            (' berhasil dikirim ke GoPay', false)
          ],
          time: '3 hari lalu',
          thumb: 'camp2'),
    ],
  };

  int get unreadCount =>
      items.values.expand((l) => l).where((n) => n.unread).length;

  int unreadIn(String tab) =>
      (items[tab] ?? const []).where((n) => n.unread).length;

  void markRead(NotificationItem n) {
    if (!n.unread) return;
    n.unread = false;
    notifyListeners();
  }

  void markAllRead() {
    for (final n in items.values.expand((l) => l)) {
      n.unread = false;
    }
    notifyListeners();
  }
}
