import 'dart:typed_data';

import 'package:flutter/material.dart';

class Person {
  const Person({
    required this.name,
    required this.username,
    this.image,
    this.gradient,
    this.initials,
    this.isBot = false,
  });

  final String name;
  final String username;

  /// Nama file di assets/images (tanpa ekstensi .webp).
  final String? image;
  final List<Color>? gradient;
  final String? initials;
  final bool isBot;

  String get shortInitials =>
      initials ??
      name
          .split(' ')
          .where((w) => w.isNotEmpty)
          .take(2)
          .map((w) => w[0])
          .join()
          .toUpperCase();

  String get firstName => name.split(' ').first;
}

class Comment {
  Comment({
    required this.author,
    this.text = '',
    required this.time,
    this.sticker,
    this.mentionTo,
    this.isMine = false,
    Map<String, int>? reactions,
    List<Comment>? replies,
  })  : reactions = reactions ?? {},
        replies = replies ?? [];

  final Person author;
  String text;
  final String time;
  final int? sticker;
  final String? mentionTo;
  final bool isMine;
  bool edited = false;
  String? myReaction;
  final Map<String, int> reactions;
  final List<Comment> replies;

  Map<String, int> get reactionTotals {
    final t = Map<String, int>.from(reactions);
    if (myReaction != null) t[myReaction!] = (t[myReaction!] ?? 0) + 1;
    t.removeWhere((_, v) => v <= 0);
    return t;
  }
}

class Post {
  Post({
    required this.id,
    required this.author,
    required this.date,
    required this.title,
    this.description = '',
    this.boldAmount,
    this.media,
    this.pinned = false,
    this.locked = false,
    required this.baseReactions,
    required this.reactionBreakdown,
    this.hideZeroComments = false,
    List<Comment>? comments,
    List<String>? gallery,
    this.mapImage = 'map',
    this.uploads = const [],
    this.isPrivate = false,
  })  : comments = comments ?? [],
        gallery = gallery ?? [media ?? 's_city'];

  final String id;
  final Person author;
  final String date;
  final String title;
  final String description;

  /// Bagian teks yang ditebalkan di akhir deskripsi (mis. "Rp. 249.000").
  final String? boldAmount;
  final String? media;
  final bool pinned;
  final bool locked;
  final int baseReactions;
  final Map<String, int> reactionBreakdown;
  final bool hideZeroComments;
  final List<Comment> comments;

  /// Foto-foto activity (untuk carousel di halaman community).
  final List<String> gallery;

  /// Gambar peta lokasi activity.
  final String mapImage;

  /// Foto yang di-upload pengguna dari galeri (activity buatan sendiri).
  final List<Uint8List> uploads;

  /// Activity hanya terlihat oleh member community.
  final bool isPrivate;

  /// Semua foto activity: hasil upload lebih dulu, lalu foto aset.
  List<ImageProvider> get photos => [
        for (final bytes in uploads) MemoryImage(bytes),
        for (final name in gallery) AssetImage('assets/images/$name.webp'),
      ];
  String? myReaction;

  /// Status tampilan di halaman community: foto ke-berapa & mode peta.
  int slide = 0;
  bool showMap = false;

  int get reactionCount => baseReactions + (myReaction != null ? 1 : 0);
}

class Community {
  Community({
    required this.key,
    required this.name,
    this.meta,
    this.gradient = const [Color(0xFFE48100), Color(0xFF5A2A00)],
    this.canJoin = false,
    required this.posts,
  });

  final String key;
  final String name;
  final String? meta;
  final List<Color> gradient;
  final bool canJoin;
  bool joinPending = false;
  final List<Post> posts;

  String get initials => name
      .replaceFirst('MAPID ', '')
      .split(' ')
      .take(2)
      .map((w) => w[0])
      .join()
      .toUpperCase();
}

class Reactor {
  const Reactor(this.person, this.emoji);
  final Person person;
  final String emoji;
}
