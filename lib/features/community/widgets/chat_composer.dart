import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/shared/widgets/sticker_emoji_panel.dart';

/// Area ketik pesan di bawah chat: lampiran (+), kolom teks, tombol
/// emoji/sticker, dan tombol kirim (mikrofon saat kosong).
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.onSendText,
    required this.onSendSticker,
  });

  final ValueChanged<String> onSendText;
  final ValueChanged<int> onSendSticker;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  bool _panelOpen = false;

  bool get _hasText => _input.text.trim().isNotEmpty;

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
    super.dispose();
  }

  void _submit() {
    if (!_hasText) {
      Toast.show(context, 'Tahan untuk merekam pesan suara');
      return;
    }
    widget.onSendText(_input.text.trim());
    _input.clear();
  }

  void _togglePanel() {
    _focus.unfocus();
    setState(() => _panelOpen = !_panelOpen);
  }

  void _insertEmoji(String emoji) {
    _input.text += emoji;
    _input.selection = TextSelection.collapsed(offset: _input.text.length);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
                24, 14, 24, _panelOpen ? 10 : (bottom > 0 ? bottom : 20)),
            child: Row(
              children: [
                Expanded(child: _buildInputPill()),
                const SizedBox(width: 12),
                _SendButton(hasText: _hasText, onTap: _submit),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _panelOpen
                ? Padding(
                    padding: EdgeInsets.only(bottom: bottom),
                    child: StickerEmojiPanel(
                      height: 260,
                      onSticker: (i) {
                        setState(() => _panelOpen = false);
                        widget.onSendSticker(i);
                      },
                      onEmoji: _insertEmoji,
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _buildInputPill() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _RoundIconButton(
            icon: AppIcons.plus,
            background: AppColors.field,
            iconColor: AppColors.ink,
            label: 'Lampiran',
            onTap: () =>
                Toast.show(context, 'Lampirkan foto, file, atau lokasi'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _input,
              focusNode: _focus,
              maxLength: 500,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submit(),
              style: AppText.figtree(16),
              decoration: InputDecoration(
                isDense: true,
                counterText: '',
                border: InputBorder.none,
                hintText: 'Type a message...',
                hintStyle: AppText.figtree(16, color: AppColors.muted),
              ),
            ),
          ),
          _RoundIconButton(
            icon: AppIcons.smile,
            background: AppColors.ink,
            iconColor: Colors.white,
            label: 'Emoji & sticker',
            onTap: _togglePanel,
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.background,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final AppIcons icon;
  final Color background;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: Center(child: AppIcon(icon, size: 15, color: iconColor)),
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.hasText, required this.onTap});
  final bool hasText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Kirim',
      child: Pressable(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration:
              const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              child: AppIcon(hasText ? AppIcons.send : AppIcons.mic,
                  key: ValueKey(hasText), size: 18, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pengganti [ChatComposer] di channel pengumuman (hanya admin yang kirim).
class BroadcastOnlyNotice extends StatelessWidget {
  const BroadcastOnlyNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      color: Colors.white,
      height: 82 + bottom,
      padding: EdgeInsets.only(bottom: bottom),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppIcon(AppIcons.lockSmall, size: 16, color: AppColors.grey7a),
          const SizedBox(width: 8),
          Text('Hanya admin yang dapat mengirim pesan',
              style: AppText.figtree(13,
                  weight: FontWeight.w500, color: AppColors.grey7a)),
        ],
      ),
    );
  }
}
