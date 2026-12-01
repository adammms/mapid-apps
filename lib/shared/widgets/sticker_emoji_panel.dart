import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/dummy_data.dart';

/// Panel pilihan sticker & emoji (dipakai di komentar dan chat).
class StickerEmojiPanel extends StatefulWidget {
  const StickerEmojiPanel({
    super.key,
    required this.onSticker,
    required this.onEmoji,
    this.onClose,
    this.height = 230,
  });

  final ValueChanged<int> onSticker;
  final ValueChanged<String> onEmoji;
  final VoidCallback? onClose;
  final double height;

  @override
  State<StickerEmojiPanel> createState() => _StickerEmojiPanelState();
}

class _StickerEmojiPanelState extends State<StickerEmojiPanel> {
  bool _stickers = true;

  Widget _tab(String label, bool on, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: on ? AppColors.ink : Colors.white,
            border: Border.all(color: AppColors.ink),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(label,
              style: AppText.figtree(12,
                  weight: FontWeight.w600,
                  color: on ? Colors.white : AppColors.ink)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Column(
        children: [
          Row(
            children: [
              _tab(
                  'Emoji', !_stickers, () => setState(() => _stickers = false)),
              const SizedBox(width: 8),
              _tab(
                  'Sticker', _stickers, () => setState(() => _stickers = true)),
              const Spacer(),
              if (widget.onClose != null)
                GestureDetector(
                  onTap: widget.onClose,
                  child: const AppIcon(AppIcons.clear,
                      size: 18, color: Color(0xFFD4D4D4)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _stickers
                ? GridView.count(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.25,
                    children: [
                      for (var i = 0; i < DummyData.stickers.length; i++)
                        GestureDetector(
                          onTap: () => widget.onSticker(i),
                          child: StickerBox(index: i),
                        ),
                    ],
                  )
                : GridView.count(
                    crossAxisCount: 8,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    children: [
                      for (final e in DummyData.emojiPicker)
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => widget.onEmoji(e),
                          child: Center(
                              child: Text(e,
                                  style: const TextStyle(fontSize: 24))),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Kotak sticker (gambar atau teks).
class StickerBox extends StatelessWidget {
  const StickerBox(
      {super.key,
      required this.index,
      this.width,
      this.height,
      this.border = true});
  final int index;
  final double? width;
  final double? height;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final img = DummyData.stickers[index];
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: border ? Colors.white : null,
        border: border ? Border.all(color: AppColors.border) : null,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: img != null
          ? Image.asset(AppAssets.image(img), fit: BoxFit.contain)
          : Padding(
              padding: const EdgeInsets.all(6),
              child: Text(DummyData.stickerText,
                  textAlign: TextAlign.center, style: AppText.figtree(14)),
            ),
    );
  }
}
