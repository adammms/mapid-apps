import 'package:flutter/material.dart';

import 'package:mapid_apps/data/models.dart';

/// Data contoh, disalin dari prototype MAPID Apps.
class DummyData {
  DummyData._();

  static const emojis = ['👍', '🔥', '😂', '💡', '📌'];

  static const me =
      Person(name: 'Samsul Sitompul', username: 'samsulsitomp', image: 'a_me');

  static const bruno = Person(
      name: 'Bruno', username: 'bot_informasi', image: 'a_bruno', isBot: true);

  static const people = <Person>[
    Person(name: 'Carl Johnson', username: 'carljohnson', image: 'a_carl'),
    Person(
        name: 'Sherlina Pasaribu',
        username: 'sherlinabutar',
        image: 'a_sherlina'),
    Person(name: 'Jack Krauser', username: 'jackkrauser', image: 'a_jack'),
    Person(name: 'Thomas Tom Haye', username: 'tomhay', image: 'a_thomas'),
    Person(
        name: 'Yasmin Nouri',
        username: 'yasminouri12',
        gradient: [Color(0xFFC2185B), Color(0xFF5A0B2B)]),
    Person(
        name: 'Hasan Sadikin',
        username: 'hasans',
        gradient: [Color(0xFF5B17D6), Color(0xFF2A0A7A)]),
    Person(
        name: 'Sinter Klass',
        username: 'pemberihadiah',
        gradient: [Color(0xFF1E9BD7), Color(0xFF0D5A99)]),
    Person(
        name: 'Muklis Alam',
        username: 'muklisalam30',
        gradient: [Color(0xFF3A8D5C), Color(0xFF1D4F33)]),
    Person(
        name: 'Nurul Fatonah',
        username: 'nurulfatonah',
        gradient: [Color(0xFF1E9BD7), Color(0xFF0B6AA8)]),
    Person(
        name: 'Ucok Putra',
        username: 'ucokputra',
        gradient: [Color(0xFFE5B800), Color(0xFF8A6D00)]),
    Person(
        name: 'Leon Kennedy',
        username: 'leonk',
        gradient: [Color(0xFF2CC600), Color(0xFF167000)]),
    Person(
        name: 'Manda Yura',
        username: 'mandayura',
        gradient: [Color(0xFFFFCB14), Color(0xFFC99A00)]),
    Person(
        name: 'Bagas Setya',
        username: 'bagassetya',
        gradient: [Color(0xFF0B3FCF), Color(0xFF061F6B)]),
    Person(
        name: 'Fidi Anggraini',
        username: 'fidianggraini',
        gradient: [Color(0xFF0C8F8F), Color(0xFF064848)]),
    Person(
        name: 'Isnaini Putri',
        username: 'isnaini',
        gradient: [Color(0xFFD97706), Color(0xFF7C3F00)]),
    Person(
        name: 'Alan Sanjaya',
        username: 'alansanjaya',
        gradient: [Color(0xFF22C55E), Color(0xFF0F7A3A)]),
  ];

  static Person p(int i) => people[i % people.length];

  // ---------- Komentar ----------
  static const _commentTexts = [
    ['Siap grakkkks', 3],
    ['Oteweh', 0],
    ['Gas pagi besok? 🏃', 1],
    ['Mantap, rutenya enak banget', 0],
    ['Ikut dong next time!', 2],
    ['Jam berapa start-nya?', 0],
    ['Keren, semangat terus 🔥', 0],
    ['Fotonya mana nih', 1],
    ['Wah deket rumahku itu', 0],
    ['Next minggu depan ya', 0],
  ];
  static const _times = [
    '12 hours ago',
    '12 hours ago',
    '13 hours ago',
    '14 hours ago',
    '1 day ago',
    '1 day ago',
    '2 days ago',
    '2 days ago',
    '3 days ago',
    '3 days ago',
  ];
  static const _replyNames = [
    'Yasmin Nouri',
    'Yang Bersangkutan',
    'Hasan Sadikin',
    'Nurul Fatonah'
  ];
  static const _replyTexts = [
    'Otw jam berapa?',
    'Gas lah 🔥',
    'Aku ikut ya',
    'Siap, nanti kabarin'
  ];
  static const _replyGradients = [
    [Color(0xFFC2185B), Color(0xFF5A0B2B)],
    [Color(0xFF1E9BD7), Color(0xFF0B6AA8)],
    [Color(0xFF5B17D6), Color(0xFF2A0A7A)],
    [Color(0xFF0B6AA8), Color(0xFF063D63)],
  ];

  static List<Comment> seedComments(int n, [int off = 0]) {
    return List.generate(n, (i) {
      final author = p(i + 9 + off);
      final row = _commentTexts[i % _commentTexts.length];
      final mention = author.username.toLowerCase();
      final replies = List.generate(row[1] as int, (k) {
        final rn = _replyNames[k % 4];
        final found = people.where((x) => x.name == rn);
        final rp = found.isNotEmpty
            ? found.first
            : Person(
                name: rn,
                username: rn.split(' ').first.toLowerCase(),
                gradient: _replyGradients[k % 4]);
        return Comment(
          author: rp,
          text: _replyTexts[k % 4],
          time: '${9 - k * 3} hours ago',
          mentionTo: mention.length > 6 ? mention.substring(0, 6) : mention,
        );
      });
      return Comment(
        author: author,
        text: row[0] as String,
        time: _times[i % _times.length],
        sticker: i == 2 ? 1 : null,
        reactions: i == 1 ? {'👍': 1} : {},
        replies: replies,
      );
    });
  }

  // ---------- Feed per community ----------
  static List<Community> communities() => [
        Community(
          key: 'cf',
          name: 'Connected Future',
          canJoin: true,
          posts: [
            Post(
              id: 'cf1',
              pinned: true,
              author: bruno,
              locked: true,
              date: 'August 13, 2024 at 8:05 AM',
              title: 'Yeeee! Ada pembayaran baru MAPID Academy',
              description: 'Uang masuk midtrans dari MAPID Academy! Sebesar ',
              boldAmount: 'Rp. 249.000',
              media: 'map',
              baseReactions: 12,
              reactionBreakdown: {'👍': 5, '🔥': 4, '😂': 3},
              hideZeroComments: true,
            ),
            Post(
              id: 'cf2',
              author: const Person(
                  name: 'Surya Pratama',
                  username: 'suryapratama',
                  initials: 'SP',
                  gradient: [Color(0xFFE48100), Colors.black]),
              date: 'August 10, 2024 at 7:05 AM',
              title: 'Morning Run',
              description: 'Jalan-jalan pagi',
              media: 'map',
              baseReactions: 12,
              reactionBreakdown: {'🔥': 6, '👍': 4, '💡': 2},
              comments: seedComments(10),
            ),
          ],
        ),
        Community(
          key: 'apps',
          name: 'MAPID APPS Team',
          meta: '24 Member · 186 Activity',
          gradient: const [Color(0xFF3D8BFD), Color(0xFF0B2A66)],
          posts: [
            Post(
              id: 'ap1',
              author: p(0),
              date: 'November 26, 2026 at 9:12 AM',
              title: 'Release MAPID Apps v2.4 🎉',
              description:
                  'Offline mode & download mission sudah live di Play Store. Cek dan kasih feedback ya!',
              media: 'map',
              baseReactions: 8,
              reactionBreakdown: {'🔥': 5, '👍': 3},
              comments: seedComments(4, 2),
            ),
            Post(
              id: 'ap2',
              author: p(1),
              date: 'November 25, 2026 at 4:30 PM',
              title: 'Uji lapangan Survey Offline',
              description:
                  'Tes geotagging wilayah cakupan di Cicendo. Sinyal hilang, data tetap tersimpan.',
              media: 'map',
              baseReactions: 5,
              reactionBreakdown: {'👍': 3, '💡': 2},
              comments: seedComments(2, 5),
            ),
            Post(
              id: 'ap3',
              author: p(2),
              date: 'November 24, 2026 at 10:02 AM',
              title: 'Sprint planning minggu depan',
              description:
                  'Agenda: revamp detail event & QR check-in. Kumpul di ruang meeting jam 10.',
              media: 's_house',
              baseReactions: 3,
              reactionBreakdown: {'📌': 3},
              comments: seedComments(1, 7),
            ),
          ],
        ),
        Community(
          key: 'teams',
          name: 'MAPID Teams',
          meta: '58 Member · 412 Activity',
          gradient: const [Color(0xFF22C55E), Color(0xFF0B4D24)],
          posts: [
            Post(
              id: 'tm1',
              author: p(3),
              date: 'November 27, 2026 at 12:10 PM',
              title: 'Makan siang bareng Jumat',
              description:
                  'Warung Edo Mother, jam 12. Yang ikut kasih reaction ya 👍',
              media: 'map',
              baseReactions: 14,
              reactionBreakdown: {'👍': 10, '😂': 4},
              comments: seedComments(6, 1),
            ),
            Post(
              id: 'tm2',
              author: p(12),
              date: 'November 23, 2026 at 8:45 AM',
              title: 'Reminder timesheet',
              description:
                  'Jangan lupa isi timesheet sebelum Senin jam 5 sore.',
              media: 's_mug',
              baseReactions: 4,
              reactionBreakdown: {'📌': 4},
            ),
          ],
        ),
        Community(
          key: 'space',
          name: 'MAPID Space',
          meta: '1.2K Member · 3.4K Activity',
          gradient: const [Color(0xFF7C3AED), Color(0xFF1E0B4D)],
          posts: [
            Post(
              id: 'sp1',
              author: p(15),
              date: 'November 28, 2026 at 7:00 PM',
              title: 'Kopdar MAPID Space · Desember',
              description:
                  'Ngobrol santai soal peta, data, dan komunitas. Sabtu, 13 Desember 2026 di Bandung.',
              media: 'poster',
              baseReactions: 31,
              reactionBreakdown: {'🔥': 18, '👍': 9, '📌': 4},
              comments: seedComments(8, 3),
            ),
            Post(
              id: 'sp2',
              author: p(4),
              date: 'November 22, 2026 at 6:20 AM',
              title: 'Spot sunrise terbaik di Lembang?',
              description:
                  'Mau mapping titik-titik sunrise buat activity bulan depan. Share lokasinya ya!',
              media: 'map',
              baseReactions: 9,
              reactionBreakdown: {'💡': 6, '👍': 3},
              comments: seedComments(5, 6),
            ),
          ],
        ),
        Community(
          key: 'catalyst',
          name: 'MAPID Catalyst',
          meta: '86 Member · 240 Activity',
          gradient: const [Color(0xFFF97316), Color(0xFF5A2100)],
          posts: [
            Post(
              id: 'ct1',
              author: p(13),
              date: 'November 29, 2026 at 3:15 PM',
              title: 'Demo Day batch 4',
              description:
                  '10 tim akan pitch solusi berbasis peta. Live di MAPID Space jam 1 siang.',
              media: 'poster',
              baseReactions: 22,
              reactionBreakdown: {'🔥': 15, '👍': 7},
              comments: seedComments(3, 4),
            ),
          ],
        ),
      ];

  /// Daftar orang yang memberi reaksi pada sebuah post / komentar.
  static List<Reactor> reactors(
      String id, Map<String, int> breakdown, String? mine) {
    final ems = <String>[];
    breakdown.forEach((e, n) => ems.addAll(List.filled(n, e)));
    final out = <Reactor>[
      for (var i = 0; i < ems.length; i++) Reactor(p(i + id.length), ems[i]),
    ];
    if (mine != null) {
      out.insert(
          0,
          Reactor(
              const Person(
                  name: 'You', username: 'samsulsitomp', image: 'a_me'),
              mine));
    }
    return out;
  }

  // ---------- Sticker ----------
  static const stickers = <String?>[
    null,
    'stk0',
    'stk1',
    'stk2',
    'stk3',
    'stk4',
    'stk5'
  ];
  static const stickerText = 'keur teu mut';
  static final emojiPicker =
      '😀😃😄😁😆😅😂🤣😊😇🙂😉😍🥰😘😋😛😜🤪😎🤩🥳😏😒😞😔😢😭😤😡🤯😳🥵🥶😱🤗🤔🤭🤫😴🤤👍👎👏🙌🙏💪🔥✨🎉💯'
          .runes
          .map(String.fromCharCode)
          .toList()
        ..add('❤️');
}
