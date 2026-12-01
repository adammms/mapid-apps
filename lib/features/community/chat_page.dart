import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/community_routes.dart';
import 'package:mapid_apps/features/community/widgets/chat_bubble.dart';
import 'package:mapid_apps/features/community/widgets/chat_composer.dart';
import 'package:mapid_apps/features/community/widgets/chat_search_bars.dart';

/// Chat grup sebuah community, termasuk pencarian pesan.
class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.id});

  /// [CommunityInfo.id] pemilik chat.
  final String id;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _scroll = ScrollController();
  final _searchQuery = TextEditingController();

  /// Key per pesan, dipakai untuk menggulir ke hasil pencarian.
  final Map<int, GlobalKey> _messageKeys = {};

  late final CommunityInfo _community;

  /// Jumlah pesan belum dibaca saat chat dibuka (untuk penanda & toast).
  late final int _unreadAtOpen;

  bool _searching = false;
  List<int> _hits = [];
  int _currentHit = 0;

  @override
  void initState() {
    super.initState();
    final provider = context.read<CommunityProvider>();
    _community = provider.byId(widget.id);
    _unreadAtOpen = _community.unread;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.markChatRead(_community);
      _scrollToEnd(animate: false);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _searchQuery.dispose();
    super.dispose();
  }

  // ---------- Kirim pesan ----------

  void _send({String? text, int? sticker}) {
    context
        .read<CommunityProvider>()
        .send(_community, text: text, sticker: sticker);
    _scrollToEnd();
  }

  void _scrollToEnd({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (animate) {
        _scroll.animateTo(end,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      } else {
        _scroll.jumpTo(end);
      }
    });
  }

  // ---------- Pencarian pesan ----------

  void _runSearch(String _) {
    final q = _searchQuery.text.trim().toLowerCase();
    final chat = _community.chat;
    setState(() {
      _hits = q.isEmpty
          ? []
          : [
              for (var i = 0; i < chat.length; i++)
                if ((chat[i].text ?? '').toLowerCase().contains(q)) i,
            ];
      // Mulai dari hasil paling baru (paling bawah).
      _currentHit = _hits.isEmpty ? 0 : _hits.length - 1;
    });
    _revealCurrentHit();
  }

  void _moveHit(int delta) {
    setState(() => _currentHit += delta);
    _revealCurrentHit();
  }

  void _revealCurrentHit() {
    if (_hits.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _messageKeys[_hits[_currentHit]]?.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target,
            alignment: .5, duration: const Duration(milliseconds: 250));
      }
    });
  }

  void _closeSearch() {
    _searchQuery.clear();
    setState(() {
      _searching = false;
      _hits = [];
    });
    _scrollToEnd();
  }

  void _leave() {
    if (_unreadAtOpen > 0) {
      Toast.show(context, 'Semua pesan ${_community.name} sudah dibaca');
    }
    Navigator.pop(context);
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    context.watch<CommunityProvider>(); // rebuild saat pesan baru masuk
    final top = MediaQuery.of(context).padding.top;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F6F6),
        body: Column(
          children: [
            Container(
              color: Colors.white,
              padding: EdgeInsets.fromLTRB(30, top + 12, 30, 14),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: _searching
                    ? ChatSearchField(
                        key: const ValueKey('search'),
                        controller: _searchQuery,
                        onChanged: _runSearch,
                        onClose: _closeSearch,
                      )
                    : _ChatHeader(
                        key: const ValueKey('header'),
                        title: _community.name,
                        onBack: _leave,
                        onSearch: () => setState(() => _searching = true),
                        onMore: () => openCommunityDetail(context, _community),
                      ),
              ),
            ),
            Expanded(child: _buildMessages()),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    if (_searching) {
      return ChatSearchResultsBar(
        query: _searchQuery.text.trim(),
        hitCount: _hits.length,
        currentHit: _currentHit,
        onPrevious: () => _moveHit(-1),
        onNext: () => _moveHit(1),
      );
    }
    if (_community.broadcastOnly) return const BroadcastOnlyNotice();
    return ChatComposer(
      onSendText: (text) => _send(text: text),
      onSendSticker: (i) => _send(sticker: i),
    );
  }

  Widget _buildMessages() {
    final chat = _community.chat;
    if (chat.isEmpty) {
      return _EmptyChat(
          broadcastOnly: _community.broadcastOnly, name: _community.name);
    }

    final unreadDividerAt = _unreadAtOpen > 0 && !_searching
        ? (chat.length - _unreadAtOpen).clamp(0, chat.length - 1)
        : -1;
    final query = _searching ? _searchQuery.text.trim() : '';

    return ListView(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      children: [
        const ChatDivider('Hari ini'),
        for (var i = 0; i < chat.length; i++) ...[
          if (i == unreadDividerAt)
            ChatDivider(
                '${_unreadAtOpen.clamp(0, chat.length)} pesan belum dibaca',
                dark: true),
          Padding(
            key: _messageKeys.putIfAbsent(i, GlobalKey.new),
            padding: const EdgeInsets.only(top: 14),
            child: ChatBubble(
              message: chat[i],
              query: query,
              isCurrentHit: _hits.isNotEmpty && _hits[_currentHit] == i,
            ),
          ),
        ],
      ],
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    super.key,
    required this.title,
    required this.onBack,
    required this.onSearch,
    required this.onMore,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback onSearch;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleIconButton(
            icon: AppIcons.back,
            borderColor: AppColors.ink,
            semanticLabel: 'Kembali',
            onTap: onBack),
        const SizedBox(width: 16),
        Expanded(
          child: Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.figtree(17, weight: FontWeight.w600)),
        ),
        CircleIconButton(
            icon: AppIcons.search,
            borderColor: AppColors.ink,
            semanticLabel: 'Cari pesan',
            onTap: onSearch),
        const SizedBox(width: 10),
        CircleIconButton(
            icon: AppIcons.dots,
            borderColor: AppColors.ink,
            semanticLabel: 'Detail community',
            onTap: onMore),
      ],
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat({required this.broadcastOnly, required this.name});
  final bool broadcastOnly;
  final String name;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(30, 90, 30, 0),
      children: [
        Image.asset(AppAssets.image('astro'), width: 180, height: 175),
        const SizedBox(height: 12),
        Text('Belum ada pesan',
            textAlign: TextAlign.center,
            style: AppText.figtree(17, weight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          broadcastOnly
              ? 'Pengumuman dari admin akan muncul di sini.'
              : 'Mulai obrolan pertama di $name!',
          textAlign: TextAlign.center,
          style: AppText.figtree(13, color: AppColors.grey7a),
        ),
      ],
    );
  }
}
