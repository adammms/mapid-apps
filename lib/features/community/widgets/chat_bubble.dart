import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/shared/sheets/profile_sheet.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';
import 'package:mapid_apps/shared/widgets/sticker_emoji_panel.dart';

/// Satu pesan chat. Pesan sendiri di kanan (biru muda), orang lain di kiri.
///
/// Bila [query] diisi, kata yang cocok disorot; [isCurrentHit] memberi warna
/// biru pada hasil pencarian yang sedang aktif.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    this.query = '',
    this.isCurrentHit = false,
  });

  final ChatMessage message;
  final String query;
  final bool isCurrentHit;

  static const _myBubbleColor = Color(0xFFDFEEFC);
  static const _hitColor = Color(0xFF2F80ED);

  @override
  Widget build(BuildContext context) {
    final sender = message.isMine ? DummyData.me : message.author!;
    final avatar = GestureDetector(
      onTap: message.isMine ? null : () => showProfileSheet(context, sender),
      child: Avatar(sender, size: 36),
    );
    final bubble = Flexible(child: _buildBubble(sender.name));

    return Row(
      mainAxisAlignment:
          message.isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: message.isMine
          ? [bubble, const SizedBox(width: 10), avatar]
          : [avatar, const SizedBox(width: 10), bubble],
    );
  }

  Widget _buildBubble(String senderName) {
    return Container(
      constraints: const BoxConstraints(minWidth: 150, maxWidth: 240),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: BoxDecoration(
        color: message.isMine ? _myBubbleColor : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SenderLine(name: senderName, role: message.role),
          if (message.sticker != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: StickerBox(
                  index: message.sticker!,
                  width: 110,
                  height: 110,
                  border: false),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: HighlightedText(
                message.text ?? '',
                query: query,
                style: AppText.figtree(14, height: 1.35),
                highlightStyle: TextStyle(
                  color: Colors.white,
                  background: Paint()
                    ..color = isCurrentHit ? _hitColor : AppColors.ink,
                ),
              ),
            ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: _DeliveryStatus(message: message),
          ),
        ],
      ),
    );
  }
}

/// Nama pengirim + label peran (Bot / Creator / Admin) bila ada.
class _SenderLine extends StatelessWidget {
  const _SenderLine({required this.name, this.role});
  final String name;
  final String? role;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(name,
              overflow: TextOverflow.ellipsis,
              style: AppText.figtree(14, weight: FontWeight.w700)),
        ),
        if (role != null) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: const Color(0xFFDBEAFB),
              border: Border.all(color: const Color(0xFF9CC3EC)),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(role!,
                style: AppText.figtree(9,
                    weight: FontWeight.w600, color: AppColors.link)),
          ),
        ],
      ],
    );
  }
}

/// Jam kirim, "Mengirim…", dan centang ganda untuk pesan sendiri.
class _DeliveryStatus extends StatelessWidget {
  const _DeliveryStatus({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message.sending ? 'Mengirim…' : message.time,
            style: AppText.figtree(11, color: AppColors.muted2)),
        if (message.isMine && !message.sending) ...[
          const SizedBox(width: 3),
          const AppIcon(AppIcons.doubleCheck, size: 14, color: AppColors.link),
        ],
      ],
    );
  }
}

/// Label kecil di tengah daftar chat, mis. "Hari ini".
class ChatDivider extends StatelessWidget {
  const ChatDivider(this.text, {super.key, this.dark = false});

  final String text;

  /// Hitam untuk penanda "N pesan belum dibaca".
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: dark ? AppColors.ink : const Color(0xFFE9E9E9),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(text,
            style: AppText.figtree(11,
                weight: FontWeight.w600,
                color: dark ? Colors.white : const Color(0xFF555555))),
      ),
    );
  }
}
