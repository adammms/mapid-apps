import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';
import 'package:mapid_apps/shared/widgets/sticker_emoji_panel.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/shared/sheets/profile_sheet.dart';
import 'package:mapid_apps/shared/sheets/reactions_sheet.dart';

/// Sheet "Comments": komentar, balasan, reaksi, sticker & emoji.
Future<void> showCommentsSheet(BuildContext context, List<Comment> comments) {
  return showAppSheet(context,
      tall: true, builder: (_) => _CommentsSheet(comments: comments));
}

class _CommentsSheet extends StatefulWidget {
  const _CommentsSheet({required this.comments});
  final List<Comment> comments;

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final Set<Comment> _openReplies = {};
  Comment? _replyTo;
  Comment? _replyParent;
  Comment? _editing;
  bool _panelOpen = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(() => setState(() {}));
    _focus.addListener(() {
      if (_focus.hasFocus && _panelOpen) setState(() => _panelOpen = false);
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _hasText => _input.text.trim().isNotEmpty;

  void _add({String text = '', int? sticker}) {
    final c = Comment(
      author: DummyData.me,
      text: text,
      sticker: sticker,
      time: 'Just now',
      isMine: true,
      mentionTo: _replyTo == null ? null : _mentionOf(_replyTo!),
    );
    setState(() {
      if (_replyParent != null) {
        _replyParent!.replies.add(c);
        _openReplies.add(_replyParent!);
      } else {
        widget.comments.add(c);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scroll.hasClients) {
            _scroll.animateTo(_scroll.position.maxScrollExtent,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut);
          }
        });
      }
      _replyTo = null;
      _replyParent = null;
    });
  }

  String _mentionOf(Comment c) {
    final u = (c.isMine ? DummyData.me.username : c.author.username)
        .toLowerCase()
        .split(' ')
        .first;
    return u.length > 8 ? u.substring(0, 8) : u;
  }

  void _submit() {
    final v = _input.text.trim();
    if (v.isEmpty) return;
    if (_editing != null) {
      setState(() {
        _editing!.text = v;
        _editing!.edited = true;
        _editing = null;
      });
      _input.clear();
      Toast.show(context, 'Komentar diperbarui');
      return;
    }
    _add(text: v);
    _input.clear();
  }

  void _startReply(Comment c, Comment parent) {
    setState(() {
      _replyTo = c;
      _replyParent = parent;
      _editing = null;
    });
    _focus.requestFocus();
  }

  void _delete(Comment c) {
    setState(() {
      if (!widget.comments.remove(c)) {
        for (final p in widget.comments) {
          p.replies.remove(c);
        }
      }
    });
    Toast.show(context, 'Komentar dihapus');
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = _replyTo != null
        ? 'Balas ${(_replyTo!.isMine ? DummyData.me : _replyTo!.author).firstName}…'
        : 'Add a comment';

    return Column(
      children: [
        const SheetHandle(),
        const SheetTitle('Comments'),
        Expanded(
          child: widget.comments.isEmpty
              ? Center(
                  child: Text(
                    'Belum ada komentar.\nJadi yang pertama berkomentar!',
                    textAlign: TextAlign.center,
                    style: AppText.figtree(14, color: AppColors.muted),
                  ),
                )
              : ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
                  children: [
                    for (final c in widget.comments) ..._thread(c),
                  ],
                ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: _panelOpen ? _panel() : const SizedBox(width: double.infinity),
        ),
        if (_editing != null)
          Container(
            color: const Color(0xFFF3F6FB),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(
              children: [
                Expanded(
                    child: Text('Mengedit komentar',
                        style: AppText.figtree(12, weight: FontWeight.w500))),
                GestureDetector(
                  onTap: () {
                    setState(() => _editing = null);
                    _input.clear();
                  },
                  child: Text('Batal',
                      style: AppText.figtree(12,
                          weight: FontWeight.w600, color: AppColors.red)),
                ),
              ],
            ),
          ),
        Container(
          decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.divider))),
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
          child: Row(
            children: [
              const Avatar(DummyData.me, size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 5, 5, 5),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.field),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _input,
                          focusNode: _focus,
                          maxLength: 300,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _submit(),
                          style: AppText.figtree(16),
                          decoration: InputDecoration(
                            isDense: true,
                            counterText: '',
                            border: InputBorder.none,
                            hintText: placeholder,
                            hintStyle:
                                AppText.figtree(16, color: AppColors.muted),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 6),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (_hasText) {
                            _submit();
                          } else {
                            _focus.unfocus();
                            setState(() => _panelOpen = !_panelOpen);
                          }
                        },
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                              color: AppColors.ink, shape: BoxShape.circle),
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 160),
                              child: AppIcon(
                                _hasText ? AppIcons.send : AppIcons.smile,
                                key: ValueKey(_hasText),
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _thread(Comment c) => [
        _row(c, parent: c, isReply: false),
        if (_openReplies.contains(c))
          for (final r in c.replies) _row(r, parent: c, isReply: true),
      ];

  Widget _row(Comment c, {required Comment parent, required bool isReply}) {
    final who = c.isMine ? DummyData.me : c.author;
    final totals = c.reactionTotals;
    final textIndent = isReply ? 44.0 : 47.0;

    return Padding(
      padding: EdgeInsets.only(left: isReply ? 47 : 0, top: 12, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => showProfileSheet(context, who),
                child: Avatar(who, size: isReply ? 34 : 37),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => showProfileSheet(context, who),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(who.name,
                          style: AppText.figtree(14, weight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('${c.time}${c.edited ? ' · edited' : ''}',
                          style: AppText.figtree(12, color: AppColors.grey7a)),
                    ],
                  ),
                ),
              ),
              _menu(c),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: textIndent, top: 12, bottom: 10),
            child: c.sticker != null
                ? StickerBox(index: c.sticker!, width: 116, height: 124)
                : Text.rich(
                    TextSpan(
                      style: AppText.figtree(16, weight: FontWeight.w500),
                      children: [
                        if (c.mentionTo != null)
                          TextSpan(
                              text: '@${c.mentionTo} ',
                              style: const TextStyle(color: AppColors.link)),
                        TextSpan(text: c.text),
                      ],
                    ),
                  ),
          ),
          Padding(
            padding: EdgeInsets.only(left: textIndent),
            child: Row(
              children: [
                if (totals.isNotEmpty) ...[
                  GestureDetector(
                    onTap: () => showReactionsSheet(context,
                        id: 'cm${c.text.length}${c.time}',
                        breakdown: c.reactions,
                        mine: c.myReaction),
                    child: Row(children: [
                      Text(totals.keys.take(3).join(),
                          style: const TextStyle(fontSize: 13)),
                      const SizedBox(width: 2),
                      Text('${totals.values.fold(0, (a, b) => a + b)}',
                          style: AppText.figtree(12, weight: FontWeight.w500)),
                    ]),
                  ),
                  const SizedBox(width: 14),
                ],
                AnchoredPopup(
                  targetAnchor: Alignment.topLeft,
                  followerAnchor: Alignment.bottomLeft,
                  offset: const Offset(-30, -8),
                  builder: (_, toggle) => GestureDetector(
                    onTap: toggle,
                    child: c.myReaction != null
                        ? Text(c.myReaction!,
                            style: const TextStyle(fontSize: 15, height: 1))
                        : const AppIcon(AppIcons.moodSmall,
                            size: 16, color: AppColors.muted),
                  ),
                  popupBuilder: (_, hide) => ReactionBar(
                    emojis: DummyData.emojis,
                    selected: c.myReaction,
                    onPick: (e) {
                      hide();
                      setState(
                          () => c.myReaction = c.myReaction == e ? null : e);
                    },
                  ),
                ),
                const SizedBox(width: 14),
                GestureDetector(
                  onTap: () => _startReply(c, parent),
                  child: Text('Reply',
                      style: AppText.figtree(12, color: AppColors.muted)),
                ),
                const Spacer(),
                if (!isReply && c.replies.isNotEmpty)
                  GestureDetector(
                    onTap: () => setState(() {
                      _openReplies.contains(c)
                          ? _openReplies.remove(c)
                          : _openReplies.add(c);
                    }),
                    child: Row(
                      children: [
                        Text(
                          _openReplies.contains(c)
                              ? 'Hide replies'
                              : 'View ${c.replies.length} replies',
                          style: AppText.figtree(12, color: AppColors.muted),
                        ),
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: _openReplies.contains(c) ? .5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: const AppIcon(AppIcons.chevronDown,
                              size: 10, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menu(Comment c) {
    Widget item(String label, Color color, VoidCallback onTap) => InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Text(label,
                style:
                    AppText.figtree(14, weight: FontWeight.w500, color: color)),
          ),
        );
    return AnchoredPopup(
      targetAnchor: Alignment.bottomRight,
      followerAnchor: Alignment.topRight,
      offset: const Offset(0, 4),
      builder: (_, toggle) => GestureDetector(
        onTap: toggle,
        child: const SizedBox(
            width: 28,
            height: 28,
            child: Center(child: AppIcon(AppIcons.dots, size: 22))),
      ),
      popupBuilder: (_, hide) => PopupMenuCard(
        children: c.isMine
            ? [
                item('Edit', AppColors.ink, () {
                  hide();
                  if (c.sticker != null) {
                    Toast.show(context, 'Sticker tidak bisa diedit');
                    return;
                  }
                  setState(() {
                    _editing = c;
                    _replyTo = null;
                    _replyParent = null;
                  });
                  _input.text = c.text;
                  _focus.requestFocus();
                }),
                item('Delete', AppColors.red, () {
                  hide();
                  _delete(c);
                }),
              ]
            : [
                item('Copy', AppColors.ink, () {
                  hide();
                  Clipboard.setData(ClipboardData(text: c.text));
                  Toast.show(context, 'Komentar disalin');
                }),
                item('Report', AppColors.red, () {
                  hide();
                  Toast.show(context, 'Komentar dilaporkan. Terima kasih!');
                }),
              ],
      ),
    );
  }

  Widget _panel() => StickerEmojiPanel(
        onClose: () => setState(() => _panelOpen = false),
        onSticker: (i) {
          setState(() => _panelOpen = false);
          _add(sticker: i);
        },
        onEmoji: (e) {
          _input.text += e;
          _input.selection =
              TextSelection.collapsed(offset: _input.text.length);
        },
      );
}
