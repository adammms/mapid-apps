import 'package:flutter/material.dart';

import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/models.dart';

/// Isi tambahan halaman community: member, media, link, dan file.
/// Semua data disalin dari prototype.
class CommunityContent {
  CommunityContent._();

  // ---------- Member ----------

  /// Member Connected Future yang punya foto (lm0…lm10 di assets).
  static const _featured = [
    ('Carl Johnson', 'carljohnson', MemberRole.creator),
    ('Sherlina Pasaribu Butar-Butar', 'sherlinabutar', MemberRole.admin),
    ('Bruno', 'botrakus', MemberRole.bot),
    ('Alex', 'alexander', MemberRole.member),
    ('John Cenna', 'johnchenna', MemberRole.member),
    ('Bento Soedrajat', 'benjaminsoeharto', MemberRole.member),
    ('Roy Marteen', 'roymarteen', MemberRole.member),
    ('Lili Marlili', 'lili', MemberRole.member),
    ('Marliana', 'marliana', MemberRole.member),
    ('Rinjani Mawardi Putri', 'rinjanimp', MemberRole.member),
    ('Rengganis Shiratal Mustaqim', 'rengganissm', MemberRole.member),
  ];

  static const _otherNames = [
    'Andi Pratama',
    'Rizky Fadillah',
    'Nadia Putri',
    'Bima Saputra',
    'Laras Ayu',
    'Dimas Haryo',
    'Fajar Nugraha',
    'Rara Kinanti',
    'Ucok Sitohang',
    'Yasmin Nouri',
    'Hasan Sadikin',
    'Sinter Klass',
    'Muklis Alam',
    'Nurul Fatonah',
    'Leon Kennedy',
    'Bagas Setya',
    'Fidi Anggraini',
    'Isnaini Putri',
    'Alan Sanjaya',
    'Roy Suryo',
    'Fujianti',
    'Thomas Tom Haye',
    'Jack Krauser',
    'Gilang Ramadhan',
    'Putri Ayuningtyas',
    'Rangga Wijaya',
    'Salsa Bila',
    'Teguh Santoso',
    'Wulan Sari',
    'Yoga Pratama',
  ];

  static const _gradients = [
    [Color(0xFF22C55E), Color(0xFF0F7A3A)],
    [Color(0xFF5B17D6), Color(0xFF2A0A7A)],
    [Color(0xFF1E9BD7), Color(0xFF0B6AA8)],
    [Color(0xFFE48100), Color(0xFF7A3D00)],
    [Color(0xFFC2185B), Color(0xFF5A0B2B)],
    [Color(0xFF0C8F8F), Color(0xFF064848)],
  ];

  /// Daftar member lengkap Connected Future (±40 orang).
  static List<CommunityMember> connectedFutureMembers() {
    final list = <CommunityMember>[
      for (final (i, (name, user, role)) in _featured.indexed)
        CommunityMember(
          Person(
              name: name,
              username: user,
              image: 'lm$i',
              isBot: role == MemberRole.bot),
          role: role,
        ),
    ];
    for (final (i, name) in _otherNames.indexed) {
      final known = DummyData.people.where((p) => p.name == name);
      list.add(CommunityMember(known.isNotEmpty
          ? known.first
          : Person(
              name: name,
              username: name
                  .toLowerCase()
                  .replaceAll(RegExp('[^a-z]'), '')
                  .padRight(12)
                  .substring(0, 12)
                  .trim(),
              gradient: _gradients[i % _gradients.length],
            )));
    }
    list.add(CommunityMember(DummyData.me, isMe: true));
    return list;
  }

  /// Member contoh untuk community lain: creator, admin, ±12 member, kamu.
  static List<CommunityMember> generatedMembers(int offset, [Person? creator]) {
    final list = <CommunityMember>[
      CommunityMember(creator ?? DummyData.p(offset), role: MemberRole.creator),
      CommunityMember(DummyData.p(offset + 1), role: MemberRole.admin),
    ];
    for (var i = 2; i < 14; i++) {
      final p = DummyData.p(offset + i);
      if (!list.any((m) => m.person.name == p.name)) {
        list.add(CommunityMember(p));
      }
    }
    list.add(CommunityMember(DummyData.me, isMe: true));
    return list;
  }

  // ---------- Media, link, file ----------

  static const connectedFutureMedia = [
    SharedMedia('garis'),
    SharedMedia('s_city', video: '0:42'),
    SharedMedia('s_mug'),
    SharedMedia('s_house'),
    SharedMedia('camp1'),
    SharedMedia('s_feet', video: '1:15'),
    SharedMedia('camp2'),
    SharedMedia('poster'),
    SharedMedia('camp3', video: '0:28'),
    SharedMedia('s_city'),
    SharedMedia('map'),
    SharedMedia('s_mug', video: '2:03'),
  ];

  static const links = [
    SharedLink('MAPID Apps v2.4 – Release Notes', 'mapid.co.id/apps/release',
        'Carl Johnson', 'Kemarin'),
    SharedLink('Rute Gowes Dago – Punclut', 'maps.app.goo.gl/dago-punclut',
        'Sherlina', '26 Nov'),
    SharedLink('Form Pendaftaran Kopdar Desember', 'forms.gle/kopdar-mapid',
        'Alan Sanjaya', '24 Nov'),
    SharedLink('Panduan Survey Offline', 'docs.mapid.co.id/survey-offline',
        'Bruno', '20 Nov'),
    SharedLink('Instagram MAPID', 'instagram.com/mapid.official',
        'Jack Krauser', '12 Nov'),
  ];

  static const files = [
    SharedFile('Proposal Kopdar Desember', 'pdf', '2,4 MB'),
    SharedFile('Rekap Peserta Catalyst', 'xlsx', '860 KB'),
    SharedFile('Notulen Rapat Komunitas', 'docx', '214 KB'),
    SharedFile('Landing Page Event', 'html', '38 KB'),
    SharedFile('styles', 'css', '12 KB'),
    SharedFile('map-widget', 'js', '64 KB'),
    SharedFile('Rundown Night Ride', 'pdf', '1,1 MB'),
    SharedFile('Data Titik Survey', 'csv', '420 KB'),
  ];

  /// Media milik [c]: Connected Future punya galeri sendiri, community lain
  /// memakai foto dari activity-nya.
  static List<SharedMedia> mediaOf(CommunityInfo c) => c.id == 'cf'
      ? connectedFutureMedia
      : [
          for (final p in c.posts)
            for (final img in p.gallery)
              if (img != 'map') SharedMedia(img),
        ];

  static List<SharedLink> linksOf(CommunityInfo c) => c.id == 'cf'
      ? links
      : (c.posts.isEmpty ? const [] : links.take(2).toList());

  static List<SharedFile> filesOf(CommunityInfo c) => c.id == 'cf'
      ? files
      : (c.posts.isEmpty ? const [] : files.take(3).toList());
}

/// Foto/video yang dibagikan di community. [video] berisi durasi bila video.
class SharedMedia {
  const SharedMedia(this.image, {this.video});
  final String image;
  final String? video;
}

class SharedLink {
  const SharedLink(this.title, this.url, this.sharedBy, this.date);
  final String title;
  final String url;
  final String sharedBy;
  final String date;
}

class SharedFile {
  const SharedFile(this.name, this.extension, this.size);
  final String name;
  final String extension;
  final String size;

  /// Warna lencana sesuai jenis file.
  Color get color => switch (extension) {
        'pdf' => const Color(0xFFE5383B),
        'xlsx' || 'csv' => const Color(0xFF1F8A4C),
        'docx' => const Color(0xFF2B6CD6),
        'html' => const Color(0xFFE36A2E),
        'css' => const Color(0xFF7B4CE0),
        _ => const Color(0xFFC9A400),
      };
}
