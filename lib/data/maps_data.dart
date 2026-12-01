import 'package:flutter/material.dart';

/// Model & data untuk layar Community MAPS (disalin dari prototype).
/// Semua koordinat (x, y) memakai sistem koordinat basemap 430×932.

class StorySlide {
  const StorySlide.image(this.image)
      : text = null,
        bg = 0;
  const StorySlide.text(this.text, this.bg) : image = null;

  final String? image;
  final String? text;
  final int bg;
}

class Story {
  const Story(this.name, this.avatar, this.caption, this.slides,
      {this.time = '45m ago', this.isMe = false, this.views = 0});

  final String name;
  final String avatar;
  final String caption;
  final List<StorySlide> slides;
  final String time;
  final bool isMe;
  final int views;

  String get firstText => slides
      .firstWhere((s) => s.text != null,
          orElse: () => StorySlide.text(caption, 0))
      .text!;
}

enum MapItemKind { activity, event }

class PhotoPin {
  const PhotoPin(this.x, this.y, this.image, this.kind);
  final double x;
  final double y;
  final String image;
  final MapItemKind kind;
}

class UserPin {
  const UserPin(this.x, this.y, this.storyIndex, this.label);
  final double x;
  final double y;
  final int storyIndex;
  final String label;
}

class MapCard {
  const MapCard(this.title, this.kind, this.date, this.image);
  final String title;
  final MapItemKind kind;
  final String date;
  final String image;
}

class MapCommunity {
  const MapCommunity({
    required this.key,
    required this.name,
    required this.avatar,
    required this.stories,
    required this.pins,
    required this.users,
    required this.cards,
  });

  final String key;
  final String name;
  final String avatar;
  final List<Story> stories;
  final List<PhotoPin> pins;
  final List<UserPin> users;
  final List<MapCard> cards;
}

class Place {
  const Place(this.name, this.category, this.x, this.y, this.distance);
  final String name;
  final String category;
  final double x;
  final double y;
  final String distance;
}

class Mission {
  const Mission(this.title, this.desc, this.reward);
  final String title;
  final String desc;
  final String reward;
}

class MapsData {
  MapsData._();

  /// Latar story bertipe teks.
  static const storyBackgrounds = [
    [Color(0xFF5199D3), Color(0xFF0B2A66)],
    [Color(0xFFF97316), Color(0xFF7C2D12)],
    [Color(0xFF22C55E), Color(0xFF0B4D24)],
    [Color(0xFFA855F7), Color(0xFF3B0764)],
  ];

  static const _a = MapItemKind.activity;
  static const _e = MapItemKind.event;

  static const communities = <MapCommunity>[
    MapCommunity(
      key: 'cf',
      name: 'Connected Future',
      avatar: 'fa0',
      stories: [
        Story('Andi Pratama', 'pa0', 'Jalan-jalan sore di Braga', [
          StorySlide.image('s_city'),
          StorySlide.text('Sore-sore enaknya jalan kaki 🚶', 0)
        ]),
        Story('Rizky Fadillah', 'pa1', 'Meninjau Keadaan Jalan Cicendo',
            [StorySlide.image('s_house')],
            time: '3h ago'),
        Story(
            'Nadia Putri',
            'pa2',
            'Tukang bakso lewat depan kos',
            [
              StorySlide.text('Ada tukang bakso lewat! 🍜 Siapa mau?', 1),
              StorySlide.image('s_mug')
            ],
            time: '5h ago'),
        Story('Ucok Sitohang', 'ucok', 'Cakung nih',
            [StorySlide.text('Cakung nih', 2)],
            time: 'Apr 11 · 21:40'),
        Story('You', 'a_me', 'Story kamu', [StorySlide.image('s_feet')],
            time: '19h ago', isMe: true, views: 43),
        Story(
            'Carl Johnson',
            'a_carl',
            'Ngopi pagi dulu ☕',
            [
              StorySlide.image('s_mug'),
              StorySlide.text('Kopi dulu baru kerja ☕', 3)
            ],
            time: '7h ago'),
        Story('Sherlina', 'a_sherlina', 'Rumah kayu estetik',
            [StorySlide.image('s_house')],
            time: '9h ago'),
        Story('Jack Krauser', 'a_jack', 'Sunset dari rooftop',
            [StorySlide.image('s_city')],
            time: '11h ago'),
      ],
      pins: [
        PhotoPin(106, 304, 'p_food', _a),
        PhotoPin(167, 416, 'p_bldg', _e)
      ],
      users: [
        UserPin(353, 226, 2, 'NGantuks'),
        UserPin(109, 513, 3, 'Cakung nih')
      ],
      cards: [
        MapCard('Kuliner Legenda Bandung', _a, '10 July 2026', 'c_food'),
        MapCard('Lari Pagi Car Free Day', _e, '12 July 2026', 'c_bldg'),
        MapCard('Bazaar Barang Antik', _e, '11 Aug 2026', 'poster'),
        MapCard('Evening Walk', _a, '20 May 2026', 'map'),
      ],
    ),
    MapCommunity(
      key: 'jk',
      name: 'Jakarta Keras',
      avatar: 'fa1',
      stories: [
        Story(
            'Bima Saputra',
            'pa1',
            'Macet parah di Sudirman',
            [
              StorySlide.image('s_city'),
              StorySlide.text('Sudirman jam 6 sore = parkiran 🚗', 1)
            ],
            time: '20m ago'),
        Story('Laras Ayu', 'pa2', 'Senja di SCBD', [StorySlide.image('s_city')],
            time: '1h ago'),
        Story(
            'Dimas Haryo', 'pa0', 'Kopi tetangga', [StorySlide.image('s_mug')],
            time: '2h ago'),
        Story('Thomas', 'a_thomas', 'Gowes ke Monas',
            [StorySlide.text('Gowes pagi ke Monas, ada yang ikut? 🚴', 0)],
            time: '4h ago'),
        Story('You', 'a_me', 'Story kamu', [StorySlide.image('s_feet')],
            time: '19h ago', isMe: true, views: 12),
        Story('Jack Krauser', 'a_jack', 'Rooftop Kemang',
            [StorySlide.image('s_house')],
            time: '6h ago'),
      ],
      pins: [
        PhotoPin(228, 300, 's_city', _e),
        PhotoPin(70, 420, 's_mug', _a),
        PhotoPin(250, 560, 'camp3', _e),
      ],
      users: [
        UserPin(300, 410, 0, 'Macet parah'),
        UserPin(150, 190, 1, 'Senja di SCBD')
      ],
      cards: [
        MapCard('Car Free Day Sudirman', _e, '7 Dec 2026', 's_city'),
        MapCard('Ngopi Bareng Blok M', _a, '2 Dec 2026', 's_mug'),
        MapCard('Night Ride Monas', _e, '14 Dec 2026', 'camp3'),
      ],
    ),
    MapCommunity(
      key: 'bnr',
      name: 'Bandung Night Ride',
      avatar: 'fa2',
      stories: [
        Story(
            'Fajar Nugraha',
            'pa0',
            'Rute malam Dago',
            [
              StorySlide.image('s_city'),
              StorySlide.text('Dago → Punclut malam ini 🌙', 3)
            ],
            time: '10m ago'),
        Story('Sherlina', 'a_sherlina', 'Siap gowes!',
            [StorySlide.text('Lampu depan sudah dicas 🔦', 2)],
            time: '1h ago'),
        Story('Carl Johnson', 'a_carl', 'Istirahat di warung',
            [StorySlide.image('s_mug')],
            time: '3h ago'),
        Story('You', 'a_me', 'Story kamu', [StorySlide.image('s_feet')],
            time: '19h ago', isMe: true, views: 27),
      ],
      pins: [PhotoPin(200, 250, 's_city', _e), PhotoPin(90, 470, 'p_food', _a)],
      users: [UserPin(280, 380, 0, 'Rute malam')],
      cards: [
        MapCard('Night Ride Dago–Punclut', _e, '5 Dec 2026', 's_city'),
        MapCard('Kopi Tengah Malam', _a, '1 Dec 2026', 's_mug'),
      ],
    ),
    MapCommunity(
      key: 'mc',
      name: 'MAPID Community',
      avatar: 'fa3',
      stories: [
        Story(
            'MAPID Official',
            'fa3',
            'Campaign PawPin dibuka!',
            [
              StorySlide.image('camp1'),
              StorySlide.text('Bagikan momen kucing di sekitarmu 🐱', 0)
            ],
            time: '1h ago'),
        Story('Alan Sanjaya', 'pa0', 'Mapping spot hiburan',
            [StorySlide.image('camp2')],
            time: '2h ago'),
        Story(
            'Nadia Putri', 'pa2', 'Catalyst Day 2', [StorySlide.image('camp3')],
            time: '6h ago'),
        Story('You', 'a_me', 'Story kamu', [StorySlide.image('s_feet')],
            time: '19h ago', isMe: true, views: 58),
      ],
      pins: [
        PhotoPin(140, 280, 'camp1', _e),
        PhotoPin(250, 470, 'camp2', _a),
        PhotoPin(60, 560, 'camp3', _e),
      ],
      users: [UserPin(300, 250, 1, 'Mapping spot')],
      cards: [
        MapCard('PawPin Challenge', _e, 'Campaign aktif', 'camp1'),
        MapCard('Hunting Spot Hiburan', _a, 'Campaign aktif', 'camp2'),
        MapCard('Day 2 MAPID Catalyst', _e, '15 Oct 2026', 'camp3'),
      ],
    ),
    MapCommunity(
      key: 'bcc',
      name: 'Bandung Creative Club',
      avatar: 'fa4',
      stories: [
        Story(
            'Rara Kinanti',
            'pa2',
            'Pameran di Braga',
            [
              StorySlide.image('s_house'),
              StorySlide.text('Pameran ilustrasi buka sampai jam 9 malam 🎨', 1)
            ],
            time: '30m ago'),
        Story('Dimas Haryo', 'pa1', 'Sketsa kota', [StorySlide.image('s_city')],
            time: '2h ago'),
        Story('You', 'a_me', 'Story kamu', [StorySlide.image('s_feet')],
            time: '19h ago', isMe: true, views: 9),
      ],
      pins: [
        PhotoPin(180, 330, 's_house', _e),
        PhotoPin(280, 520, 's_mug', _a)
      ],
      users: [UserPin(90, 240, 0, 'Pameran Braga')],
      cards: [
        MapCard('Pameran Ilustrasi Braga', _e, '6 Dec 2026', 's_house'),
        MapCard('Sketch Walk Asia Afrika', _a, '29 Nov 2026', 's_city'),
      ],
    ),
  ];

  static const places = <Place>[
    Place('Kupat Tahu Petis', 'Kuliner', 181, 293, '350 m'),
    Place('Cuanki Jaula', 'Kuliner', 181, 182, '420 m'),
    Place('Mie Karet Cicendo', 'Kuliner', 283, 343, '500 m'),
    Place('Bacang Konghu Zhuen', 'Kuliner', 44, 477, '650 m'),
    Place("Zha's", 'Kuliner', 103, 150, '700 m'),
    Place('Budi Mart', 'Belanja', 73, 319, '380 m'),
    Place('Kost Raraos', 'Penginapan', 106, 231, '450 m'),
    Place('Kristalia Hotel', 'Penginapan', 332, 170, '800 m'),
    Place('Graha Bhayangkara', 'Gedung', 275, 246, '600 m'),
    Place('RS. Mata Cicendo', 'Kesehatan', 266, 507, '550 m'),
    Place('Kantor Kec. Cicendo', 'Pemerintahan', 305, 750, '900 m'),
  ];

  static const missions = <Mission>[
    Mission('Menu Go!', 'Foto menu & struk tempat makan', 'Rp 5.000 / survey'),
    Mission('PawPin Challenge', 'Temukan anabul di sekitarmu', 'Campaign'),
    Mission('Hunting Spot Hiburan', 'Petakan lokasi hiburan & kesenian',
        'Campaign'),
    Mission(
        'Day 2 MAPID Catalyst', 'Bagikan pengalaman Catalyst 2026', 'Campaign'),
  ];
}
