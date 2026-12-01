import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:mapid_apps/data/community_content.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/models.dart';

/// Event milik sebuah community.
class CommEvent {
  const CommEvent(this.title, this.date, this.image, this.status, this.people);
  final String title;
  final String date;
  final String image;

  /// 'UPCOMING' atau 'ENDED'
  final String status;
  final String people;

  bool get ended => status == 'ENDED';
}

/// Satu pesan di chat grup.
class ChatMessage {
  ChatMessage({
    this.author,
    this.role,
    this.text,
    this.sticker,
    required this.time,
    this.isMine = false,
    this.sending = false,
  });

  final Person? author;
  final String? role;
  final String? text;
  final int? sticker;
  String time;
  final bool isMine;
  bool sending;
}

/// Peran member di community. String kosong = member biasa.
abstract final class MemberRole {
  static const creator = 'Creator';
  static const admin = 'Admin';
  static const bot = 'Bot';
  static const member = '';
}

/// Satu member community.
class CommunityMember {
  CommunityMember(this.person,
      {this.role = MemberRole.member, this.isMe = false});

  final Person person;
  String role;
  final bool isMe;

  bool get isCreator => role == MemberRole.creator;
  bool get isAdmin => role == MemberRole.admin;
}

/// Community yang diikuti pengguna, beserta isi halamannya.
class CommunityInfo {
  CommunityInfo({
    required this.id,
    required this.name,
    required this.description,
    this.avatar,
    this.avatarBytes,
    this.gradient = const [Color(0xFF5199D3), Color(0xFF0B2A66)],
    required this.cover,
    this.coverBytes,
    required this.memberCount,
    required this.activityCount,
    required this.eventCount,
    required this.posts,
    required this.events,
    required this.chat,
    this.broadcastOnly = false,
    this.unread = 0,
    List<CommunityMember>? members,
    this.createdByMe = false,
  }) : members = members ?? [];

  final String id;

  // Bisa diubah lewat halaman Edit Community.
  String name;
  String description;

  /// Nama file avatar di assets (tanpa .webp), atau [avatarBytes] dari galeri.
  final String? avatar;
  Uint8List? avatarBytes;
  final List<Color> gradient;
  final String cover;
  Uint8List? coverBytes;

  /// Jumlah member/activity untuk ditampilkan, mis. "3K".
  final String memberCount;
  final String activityCount;
  final String eventCount;
  final List<Post> posts;
  final List<CommEvent> events;
  final List<ChatMessage> chat;

  /// Hanya admin yang boleh mengirim pesan (channel pengumuman).
  bool broadcastOnly;
  int unread;

  /// Daftar member lengkap (halaman Detail & List Member).
  final List<CommunityMember> members;

  /// Pengguna adalah creator; creator tidak bisa langsung keluar.
  final bool createdByMe;

  /// Waktu di-pin (null = tidak di-pin). Yang terbaru di atas.
  DateTime? pinnedAt;

  String get initials => name
      .replaceFirst(RegExp('MAPID ', caseSensitive: false), '')
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0])
      .join()
      .toUpperCase();

  String get slug => name.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
}

class CommunityData {
  CommunityData._();

  static const _alan = Person(
      name: 'Alan Sanjaya',
      username: 'alansanjaya',
      initials: 'AS',
      gradient: [Color(0xFF22C55E), Color(0xFF0F7A3A)]);
  static const _roy = Person(
      name: 'Roy Suryo',
      username: 'roysuryo',
      initials: 'RS',
      gradient: [Color(0xFF7C3AED), Color(0xFF3B0764)]);
  static const _fuji = Person(
      name: 'Fujianti',
      username: 'fujianti',
      initials: 'FJ',
      gradient: [Color(0xFFEC4899), Color(0xFF831843)]);
  static const _carl =
      Person(name: 'Carl Johnson', username: 'carljohnson', image: 'a_carl');
  static const _sherlina =
      Person(name: 'Sherlina', username: 'sherlinabutar', image: 'a_sherlina');

  static Post _p(String id, Person a, String d, String title, String desc,
          List<String> gallery, int r, Map<String, int> rc, int nc,
          [String map = 'map']) =>
      Post(
        id: id,
        author: a,
        date: d,
        title: title,
        description: desc,
        gallery: gallery,
        mapImage: map,
        baseReactions: r,
        reactionBreakdown: rc,
        comments: DummyData.seedComments(nc, id.length + 2),
      );

  static ChatMessage _m(Person p, String t, String h, [String? role]) =>
      ChatMessage(author: p, text: t, time: h, role: role);
  static ChatMessage _me(String t, String h) =>
      ChatMessage(text: t, time: h, isMine: true);

  /// Membangun daftar community. Post untuk community MAPID memakai objek
  /// yang sama dengan feed Home, jadi reaksi & komentar ikut tersinkron.
  static List<CommunityInfo> build(List<Community> homeFeeds) {
    List<Post> feed(String key) =>
        homeFeeds.firstWhere((c) => c.key == key).posts;
    const p = DummyData.p;

    return [
      CommunityInfo(
        id: 'cf',
        members: CommunityContent.connectedFutureMembers(),
        name: 'Connected Future',
        description:
            'Community MAPID untuk berbagi activity, event, dan cerita seru di sekitar Bandung. Yuk explore dan kontribusi bareng!',
        avatar: 'cm0',
        cover: 'cfcover',
        memberCount: '3K',
        activityCount: '1.2K',
        eventCount: '20',
        broadcastOnly: true,
        unread: 30,
        posts: [
          _p(
              'a1',
              _alan,
              'November 30, 2026 at 6:10 AM',
              'Anniversary Garis Keras Parung',
              'Gowes bareng 40 km, mampir ngopi di warkop langganan ☕',
              ['garis', 's_mug', 's_city', 's_house'],
              13,
              {'🔥': 7, '👍': 4, '😂': 2},
              5),
          _p(
              'a2',
              _roy,
              'November 29, 2026 at 4:30 PM',
              'Evening Walk',
              'Jalan-jalan sore keliling Cicendo',
              ['s_house', 's_city'],
              9,
              {'👍': 6, '💡': 3},
              2,
              'map2'),
          _p(
              'a3',
              p(0),
              'November 29, 2026 at 7:45 AM',
              'Ngopi Pagi di Braga',
              'Kopi susu gula aren sebelum mulai kerja ☕',
              ['s_mug', 's_house'],
              21,
              {'🔥': 12, '😂': 5, '👍': 4},
              8,
              'map3'),
          _p(
              'a4',
              p(1),
              'November 28, 2026 at 9:20 PM',
              'Night Ride Dago',
              'Dago → Punclut, lampu kota dari atas cakep banget',
              ['s_city', 's_feet'],
              17,
              {'🔥': 10, '👍': 7},
              4),
          _p(
              'a5',
              p(2),
              'November 28, 2026 at 2:05 PM',
              'Survey Spot Hiburan',
              'Mapping 6 titik kesenian di sekitar Braga untuk campaign Hunting Spot Hiburan',
              ['camp2', 's_house'],
              8,
              {'💡': 5, '📌': 3},
              3,
              'map2'),
          _p(
              'a6',
              p(3),
              'November 27, 2026 at 5:50 PM',
              'Sunset di Rooftop',
              'Langit lagi bagus-bagusnya sore ini',
              ['s_city'],
              24,
              {'🔥': 14, '👍': 10},
              6,
              'map3'),
          _p(
              'a7',
              _fuji,
              'November 27, 2026 at 3:30 PM',
              'Menyambangi Warga',
              'Sambil jalan-jalan sore, ngobrol sama warga sekitar',
              ['s_feet'],
              6,
              {'👍': 6},
              1),
          _p(
              'a8',
              p(15),
              'November 26, 2026 at 8:00 AM',
              'PawPin: Si Oren Penjaga Warung',
              'Nemu anabul lucu di warung depan kantor kecamatan 🐱',
              ['camp1', 's_feet'],
              31,
              {'😂': 15, '🔥': 10, '👍': 6},
              9,
              'map2'),
        ],
        events: const [
          CommEvent('Bazaar Barang Antik Menggelitik',
              'Sel, 11 Aug 2026 · 08:53 AM', 'poster', 'UPCOMING', '100+'),
          CommEvent('Lari Pagi Car Free Day', 'Min, 7 Dec 2026 · 06:00 AM',
              's_city', 'UPCOMING', '250+'),
          CommEvent('Kopdar MAPID Space · Desember',
              'Sab, 13 Dec 2026 · 01:00 PM', 'camp3', 'UPCOMING', '80+'),
          CommEvent('Anniversary Garis Keras Parung',
              'Sab, 29 Nov 2026 · 07:00 AM', 'garis', 'ENDED', '40+'),
        ],
        chat: [
          _m(
              DummyData.bruno,
              '📢 Selamat datang di Connected Future! Channel ini khusus pengumuman dari admin.',
              '08.00',
              'Bot'),
          _m(
              _carl,
              'Pendaftaran Kopdar MAPID Space · Desember sudah dibuka. Link-nya ada di Media, Links or File ya.',
              '09.12',
              'Creator'),
          _m(
              _sherlina,
              'Reminder: Lari Pagi Car Free Day hari Minggu jam 06.00 di Sudirman 🏃',
              '10.30',
              'Admin'),
          _m(
              DummyData.bruno,
              'Ada 8 activity baru minggu ini. Cek tab Activity!',
              '12.00',
              'Bot'),
        ],
      ),
      CommunityInfo(
        id: 'pgk',
        members: CommunityContent.generatedMembers(1),
        name: 'Parung Garis Keras',
        description:
            'Satu sepeda, seribu cerita, satu tujuan. Komunitas gowes santai (dan suka ngaret) dari Parung.',
        avatar: 'cm1',
        cover: 'garis',
        memberCount: '422',
        activityCount: '90',
        eventCount: '2',
        posts: [
          _p(
              'pg1',
              p(1),
              'November 29, 2026 at 7:00 AM',
              'Anniversary Garis Keras Parung',
              'Masih solid, masih kompak, masih suka ngaret juga~',
              ['garis', 's_mug'],
              40,
              {'🔥': 22, '😂': 12, '👍': 6},
              6),
          _p(
              'pg2',
              p(2),
              'November 22, 2026 at 5:30 AM',
              'Gowes Subuh Parung–Bogor',
              '42 km, mampir sarapan bubur di Cibinong',
              ['s_city', 's_feet'],
              18,
              {'🔥': 10, '👍': 8},
              3),
          _p(
              'pg3',
              p(11),
              'November 15, 2026 at 4:10 PM',
              'Ngopi di Warkop Tanpa Nama',
              'Nongkrong dulu, gowes kemudian ☕',
              ['s_mug'],
              11,
              {'😂': 7, '👍': 4},
              2),
        ],
        events: const [
          CommEvent('Gowes Subuh Parung–Bogor Vol. 2',
              'Min, 7 Dec 2026 · 05:00 AM', 's_city', 'UPCOMING', '60+'),
          CommEvent('Anniversary Garis Keras Parung',
              'Sab, 29 Nov 2026 · 07:00 AM', 'garis', 'ENDED', '40+'),
        ],
        chat: [
          _m(p(1), 'Besok jadi gowes subuh kan?', '20.11'),
          _m(p(2), 'Jadi dong, kumpul di pertigaan jam 5 teng', '20.13'),
          _m(p(11), 'Jam 5 versi Parung = jam 6 ya 😂', '20.14'),
          _me('Aku bawa kopi sachet buat istirahat', '20.20'),
          _m(p(1), 'Mantap! Jangan lupa lampu depan', '20.22'),
        ],
      ),
      CommunityInfo(
        id: 'cop',
        members: CommunityContent.generatedMembers(3),
        name: 'Cyclist OP',
        description:
            'Komunitas pesepeda trail & offroad. Jalur hutan, tanjakan, dan lumpur adalah teman kami.',
        avatar: 'cm2',
        cover: 's_house',
        memberCount: '120',
        activityCount: '100',
        eventCount: '0',
        unread: 5,
        posts: [
          _p(
              'co1',
              p(3),
              'November 27, 2026 at 6:45 AM',
              'Trail Hutan Pinus Cikole',
              'Jalur basah habis hujan, licin tapi seru',
              ['s_city'],
              9,
              {'🔥': 6, '👍': 3},
              2),
          _p(
              'co2',
              p(0),
              'November 20, 2026 at 8:00 AM',
              'Servis Sepeda Bareng',
              'Ganti kampas rem & cek rantai sebelum musim hujan',
              ['s_house', 's_mug'],
              5,
              {'👍': 5},
              1),
        ],
        events: const [],
        chat: [
          _m(p(3), 'Ada yang mau trail Sabtu ini?', '19.02'),
          _m(p(0), 'Aku ikut, jalur Cikole?', '19.10'),
        ],
      ),
      CommunityInfo(
        id: 'pr',
        members: CommunityContent.generatedMembers(5),
        name: 'PasteuRun',
        description:
            'Komunitas lari di sekitar Pasteur, Bandung. Lari pagi, lari malam, yang penting konsisten!',
        avatar: 'cm3',
        cover: 'prcover',
        memberCount: '101',
        activityCount: '2.2K',
        eventCount: '20',
        unread: 10,
        posts: [
          _p(
              'pr1',
              _alan,
              'November 30, 2026 at 5:40 AM',
              'Morning Run Pasteur',
              '5K santai sebelum kerja',
              ['s_feet', 's_city'],
              14,
              {'🔥': 8, '👍': 6},
              4),
          _p(
              'pr2',
              _roy,
              'November 28, 2026 at 8:20 PM',
              'Night Run Pasteur',
              'Lampu kota bikin semangat 🌃',
              ['s_city'],
              10,
              {'🔥': 6, '💡': 4},
              2),
          _p('pr3', p(10), 'November 25, 2026 at 6:00 AM', 'Interval Training',
              '8×400m di Lapangan Bumi Asri', ['s_feet'], 7, {'👍': 7}, 1),
        ],
        events: const [
          CommEvent('PasteuRun 10K', 'Min, 14 Dec 2026 · 05:30 AM', 'prcover',
              'UPCOMING', '150+'),
          CommEvent('Night Run Pasteur', 'Jum, 5 Dec 2026 · 07:30 PM', 's_city',
              'UPCOMING', '45+'),
        ],
        chat: [
          _m(_carl, 'Test', '22.00'),
          _m(_sherlina, 'Test mulu perasaan', '22.01'),
          _m(
              const Person(
                  name: 'Jack Krauser',
                  username: 'jackkrauser',
                  image: 'a_jack'),
              'Test mulu perasaan(2)...',
              '22.02'),
          _me('Test mulu perasaan', '22.03'),
          _m(
              const Person(
                  name: 'Leon',
                  username: 'leonk',
                  initials: 'L',
                  gradient: [Color(0xFF2CC600), Color(0xFF2CC600)]),
              'Iya dari kemaren test mulu',
              '22.04'),
          _m(
              const Person(
                  name: 'Manda',
                  username: 'mandayura',
                  initials: 'M',
                  gradient: [Color(0xFFFFCB14), Color(0xFFFFCB14)]),
              'Ada berita burung kahhh temen2?',
              '22.05'),
        ],
      ),
      CommunityInfo(
        id: 'apps',
        members: CommunityContent.generatedMembers(0, p(0)),
        name: 'MAPID APPS Team',
        description:
            'Ruang diskusi tim MAPID Apps: rilis, bug, sprint, dan ide fitur baru.',
        gradient: const [Color(0xFF3D8BFD), Color(0xFF0B2A66)],
        cover: 'camp3',
        memberCount: '24',
        activityCount: '186',
        eventCount: '1',
        unread: 4,
        posts: feed('apps'),
        events: const [
          CommEvent('Demo Sprint v2.5', 'Jum, 5 Dec 2026 · 03:00 PM', 'camp3',
              'UPCOMING', '24'),
        ],
        chat: [
          _m(p(0), 'v2.4 sudah live di Play Store 🎉', '09.15'),
          _m(p(1), 'Mantap! Crash report offline mode sudah turun 80%',
              '09.20'),
          _m(p(2), 'Jangan lupa sprint planning Senin jam 10', '09.31'),
          _me('Siap, aku siapkan daftar bug prioritas', '09.40'),
        ],
      ),
      CommunityInfo(
        id: 'teams',
        members: CommunityContent.generatedMembers(3, p(3)),
        name: 'MAPID Teams',
        description:
            'Komunitas seluruh tim MAPID. Info kantor, acara internal, dan kabar seru.',
        gradient: const [Color(0xFF22C55E), Color(0xFF0B4D24)],
        cover: 's_mug',
        memberCount: '58',
        activityCount: '412',
        eventCount: '1',
        posts: feed('teams'),
        events: const [
          CommEvent('Makan Siang Bareng Jumat', 'Jum, 5 Dec 2026 · 12:00 PM',
              's_mug', 'UPCOMING', '30+'),
        ],
        chat: [
          _m(p(3), 'Jumat makan di Warung Edo Mother ya', '11.02'),
          _m(p(12), 'Ikut! Jangan lupa isi timesheet dulu 😄', '11.10'),
        ],
      ),
      CommunityInfo(
        id: 'space',
        members: CommunityContent.generatedMembers(15, p(15)),
        name: 'MAPID Space',
        description:
            'Komunitas terbuka untuk pecinta peta, data, dan komunitas di seluruh Indonesia.',
        gradient: const [Color(0xFF7C3AED), Color(0xFF1E0B4D)],
        cover: 'camp2',
        memberCount: '1.2K',
        activityCount: '3.4K',
        eventCount: '1',
        unread: 2,
        posts: feed('space'),
        events: const [
          CommEvent('Kopdar MAPID Space · Desember',
              'Sab, 13 Dec 2026 · 01:00 PM', 'camp3', 'UPCOMING', '80+'),
        ],
        chat: [
          _m(p(15), 'Kopdar Desember di Bandung, siapa mau jadi panitia?',
              '19.40'),
          _m(p(4), 'Aku bantu dokumentasi!', '19.52'),
        ],
      ),
      CommunityInfo(
        id: 'catalyst',
        members: CommunityContent.generatedMembers(13, p(13)),
        name: 'MAPID Catalyst',
        description:
            'Program inkubasi solusi berbasis peta. Pitch, mentoring, dan demo day.',
        gradient: const [Color(0xFFF97316), Color(0xFF5A2100)],
        cover: 'camp3',
        memberCount: '86',
        activityCount: '240',
        eventCount: '2',
        posts: feed('catalyst'),
        events: const [
          CommEvent('Demo Day Batch 4', 'Sel, 9 Dec 2026 · 01:00 PM', 'camp3',
              'UPCOMING', '200+'),
          CommEvent('Mentoring Session #6', 'Kam, 4 Dec 2026 · 04:00 PM',
              'camp1', 'UPCOMING', '40+'),
        ],
        chat: [
          _m(p(13), 'Deck final dikumpulkan paling lambat Senin', '16.05'),
        ],
      ),
    ];
  }
}
