import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/features/home/home_provider.dart';

/// State My Community: daftar community, pin, chat, dan community baru.
class CommunityProvider extends ChangeNotifier {
  CommunityProvider(HomeProvider home)
      : _all = CommunityData.build(home.communities);

  final List<CommunityInfo> _all;

  /// Community yang sudah ditinggalkan. Tetap disimpan agar halaman yang
  /// sedang menutup (animasi kembali) tidak error saat mencarinya.
  final List<CommunityInfo> _left = [];

  /// Community yang di-pin selalu di atas (terbaru lebih dulu).
  List<CommunityInfo> get sorted {
    final pinned = _all.where((c) => c.pinnedAt != null).toList()
      ..sort((a, b) => b.pinnedAt!.compareTo(a.pinnedAt!));
    return [...pinned, ..._all.where((c) => c.pinnedAt == null)];
  }

  CommunityInfo byId(String id) =>
      [..._all, ..._left].firstWhere((c) => c.id == id);

  /// Community tempat [post] berada, atau null bila tidak ditemukan.
  CommunityInfo? communityOf(Post post) {
    for (final c in _all) {
      if (c.posts.contains(post)) return c;
    }
    return null;
  }

  /// Mengembalikan true bila community sekarang di-pin.
  bool togglePin(CommunityInfo c) {
    c.pinnedAt = c.pinnedAt == null ? DateTime.now() : null;
    notifyListeners();
    return c.pinnedAt != null;
  }

  void markChatRead(CommunityInfo c) {
    if (c.unread == 0) return;
    c.unread = 0;
    notifyListeners();
  }

  void toggleReaction(Post p, String emoji) {
    p.myReaction = p.myReaction == emoji ? null : emoji;
    notifyListeners();
  }

  void refresh() => notifyListeners();

  void send(CommunityInfo c, {String? text, int? sticker}) {
    final now = DateTime.now();
    final m = ChatMessage(
      text: text,
      sticker: sticker,
      isMine: true,
      sending: true,
      time:
          '${now.hour.toString().padLeft(2, '0')}.${now.minute.toString().padLeft(2, '0')}',
    );
    c.chat.add(m);
    notifyListeners();
    // Simulasi pengiriman ke server.
    Timer(const Duration(milliseconds: 600), () {
      m.sending = false;
      notifyListeners();
    });
  }

  CommunityInfo create(String name, String description, Uint8List image) {
    final c = CommunityInfo(
      id: 'n${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      avatarBytes: image,
      cover: 'cfcover',
      coverBytes: image,
      memberCount: '1',
      activityCount: '0',
      eventCount: '0',
      posts: [],
      events: const [],
      chat: [],
      members: [
        CommunityMember(DummyData.me, role: MemberRole.creator, isMe: true)
      ],
      createdByMe: true,
    );
    _all.insert(0, c);
    notifyListeners();
    return c;
  }

  // ---------- Detail & edit community ----------

  /// True bila ada community lain dengan nama yang sama (tanpa beda huruf).
  bool isNameTaken(String name, {required CommunityInfo except}) => _all.any(
      (c) => c != except && c.name.toLowerCase() == name.trim().toLowerCase());

  void saveEdits(
    CommunityInfo c, {
    required String name,
    required String description,
    required bool broadcastOnly,
    Uint8List? avatarBytes,
    Uint8List? coverBytes,
  }) {
    c
      ..name = name
      ..description = description
      ..broadcastOnly = broadcastOnly
      ..avatarBytes = avatarBytes ?? c.avatarBytes
      ..coverBytes = coverBytes ?? c.coverBytes;
    notifyListeners();
  }

  void leave(CommunityInfo c) {
    _all.remove(c);
    _left.add(c);
    notifyListeners();
  }

  void setRole(CommunityMember member, String role) {
    member.role = role;
    notifyListeners();
  }

  void removeMember(CommunityInfo c, CommunityMember member) {
    c.members.remove(member);
    notifyListeners();
  }

  // ---------- Activity ----------

  /// Menaruh activity baru di paling atas daftar activity [c].
  void addActivity(CommunityInfo c, Post post) {
    c.posts.insert(0, post);
    notifyListeners();
  }
}
