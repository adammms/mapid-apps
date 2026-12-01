import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/models.dart';

/// Status event seperti yang tampil di label cover.
abstract final class EventStatus {
  static const upcoming = 'UPCOMING';
  static const ended = 'ENDED';
}

/// Satu event lengkap untuk halaman Detail Event.
///
/// Data sosial (reaksi & komentar) disimpan di [post] supaya bisa memakai
/// komponen yang sama dengan activity (ReactionButton, CommentCountButton,
/// halaman lokasi).
class EventInfo {
  EventInfo({
    required this.id,
    required String title,
    required this.image,
    required this.day,
    required this.time,
    String description = 'Yuk ikut dan ramaikan event ini bareng teman-teman!',
    this.status = EventStatus.upcoming,
    this.people = '100+',
    this.friendsGoing = 17,
    int commentCount = 5,
    Person? host,
    bool joined = false,
  })  : _joined = joined,
        post = Post(
          id: 'event-$id',
          author: host ?? DummyData.p(3),
          date: day,
          title: title,
          description: description,
          media: image,
          baseReactions: 0,
          reactionBreakdown: const {},
          comments: DummyData.seedComments(commentCount, 2),
        );

  /// Id unik, dipakai juga untuk kode tiket QR.
  final String id;

  /// Nama file gambar cover (tanpa ekstensi) di `assets/images/`.
  final String image;

  /// Hari & tanggal, mis. "Saturday, July 30 2026".
  final String day;

  /// Jam mulai–selesai, mis. "08:00 AM - 10:00 PM".
  final String time;

  /// [EventStatus.upcoming] atau [EventStatus.ended].
  final String status;

  /// Jumlah peserta, mis. "100+".
  final String people;

  /// Jumlah teman yang ikut (ditampilkan sebagai tumpukan avatar).
  final int friendsGoing;

  /// Judul, deskripsi, reaksi, dan komentar event.
  final Post post;

  bool _joined;

  String get title => post.title;
  String get description => post.description;
  bool get ended => status == EventStatus.ended;

  /// Event yang sudah selesai dianggap sudah diikuti (tampil sebagai riwayat).
  bool get joined => _joined || ended;
  set joined(bool value) => _joined = value;

  /// Isi QR Code tiket yang ditunjukkan ke panitia.
  String get ticketCode => 'MAPID-EVENT:$id:${DummyData.me.username}';
}

/// Data dummy event. Ganti dengan respons API saat backend siap.
abstract final class EventData {
  static const anniversaryId = 'anniversary-parung-garis-keras';
  static const bazaarId = 'bazaar-barang-antik-menggelitik';
  static const kopdarId = 'kopdar-mapid-space-desember';

  /// Event yang sudah dikenal sejak awal (dipakai notifikasi).
  static List<EventInfo> seeds() => [
        EventInfo(
          id: anniversaryId,
          title: 'Anniversary - PARUNG GARIS KERAS',
          description: 'Masih Solid, Masih Kompak, Masih Ngaret juga~',
          image: 'garis',
          day: 'Saturday, July 30 2026',
          time: '08:00 AM - 10:00 PM',
          joined: true,
        ),
        EventInfo(
          id: bazaarId,
          title: 'Bazaar Barang Antik Menggelitik',
          description:
              'Berburu barang antik unik dari kolektor se-Bandung. Ada musik akustik juga!',
          image: 'poster',
          day: 'Sel, 11 Aug 2026',
          time: '08:53 AM - 05:00 PM',
          commentCount: 3,
          joined: true,
        ),
        EventInfo(
          id: kopdarId,
          title: 'Kopdar MAPID Space · Desember',
          description:
              'Kopi darat akhir tahun komunitas MAPID Space. Sharing project peta dan networking.',
          image: 's_mug',
          day: 'Sab, 20 Dec 2026',
          time: '01:00 PM - 05:00 PM',
          people: '50+',
          friendsGoing: 6,
        ),
      ];

  /// Membuat id dari judul, mis. "Night Run Pasteur" → "night-run-pasteur".
  static String idFromTitle(String title) => title
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');

  /// Membuat event dari data ringkas di kartu (peta / community).
  ///
  /// [date] boleh berisi jam setelah " · ", mis. "Min, 7 Dec 2026 · 05:00 AM".
  static EventInfo fromListing({
    required String title,
    required String image,
    required String date,
    String status = EventStatus.upcoming,
    String people = '100+',
  }) {
    final parts = date.split(' · ');
    final start = parts.length > 1 ? parts[1] : '08:00 AM';
    return EventInfo(
      id: idFromTitle(title),
      title: title,
      image: image,
      day: parts.first,
      time: '$start - Selesai',
      status: status,
      people: people,
    );
  }
}
