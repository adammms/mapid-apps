import 'package:flutter/material.dart';

import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/models.dart';

/// Jenis hasil pencarian global.
enum SearchKind { community, user, activity }

/// Satu item yang bisa dicari di halaman Search.
class SearchResult {
  SearchResult.community(this.title, this.subtitle, this.gradient, this.key)
      : kind = SearchKind.community,
        person = null,
        post = null;

  SearchResult.user(Person p)
      : kind = SearchKind.user,
        title = p.name,
        subtitle = '@${p.username}',
        person = p,
        gradient = null,
        key = null,
        post = null;

  SearchResult.activity(Post p, String communityName)
      : kind = SearchKind.activity,
        title = p.title,
        subtitle = '${p.author.name} · $communityName',
        post = p,
        person = null,
        gradient = null,
        key = null;

  final SearchKind kind;
  final String title;
  final String subtitle;

  /// Hanya untuk [SearchKind.community].
  final List<Color>? gradient;
  final String? key;

  /// Hanya untuk [SearchKind.user].
  final Person? person;

  /// Hanya untuk [SearchKind.activity].
  final Post? post;

  /// Teks yang dicocokkan dengan kata kunci.
  String get searchableText => switch (kind) {
        SearchKind.community => title,
        SearchKind.user => '${person!.name} ${person!.username}',
        SearchKind.activity => '${post!.title} ${post!.description}',
      };

  String get initials => title
      .replaceFirst('MAPID ', '')
      .split(' ')
      .take(2)
      .map((w) => w[0])
      .join()
      .toUpperCase();
}

/// Membangun daftar semua item yang bisa dicari dari feed Home.
List<SearchResult> buildSearchIndex(List<Community> feeds) => [
      for (final c in feeds)
        SearchResult.community(
          c.name,
          c.meta ?? '3K Member · 1.2K Activity',
          c.meta == null
              ? const [Color(0xFFE48100), Color(0xFF5A2A00)]
              : c.gradient,
          c.key,
        ),
      SearchResult.community('PasteRun', '101 Member · 2.2K Activity',
          const [Color(0xFFF59E0B), Color(0xFF7C2D12)], 'pr'),
      SearchResult.community('Parung Garis Keras', '422 Member · 90 Activity',
          const [Color(0xFF334155), Color(0xFF0F172A)], 'pgk'),
      for (final p in DummyData.people) SearchResult.user(p),
      SearchResult.user(DummyData.bruno),
      for (final c in feeds)
        for (final p in c.posts) SearchResult.activity(p, c.name),
    ];
