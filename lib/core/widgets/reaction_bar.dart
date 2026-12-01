import 'package:flutter/material.dart';

/// Bar hitam berisi pilihan emoji reaksi. Emoji [selected] diberi latar.
class ReactionBar extends StatelessWidget {
  const ReactionBar({
    super.key,
    required this.emojis,
    required this.selected,
    required this.onPick,
  });

  final List<String> emojis;
  final String? selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF121212),
      borderRadius: BorderRadius.circular(28),
      elevation: 8,
      shadowColor: Colors.black38,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final e in emojis)
              _EmojiButton(
                emoji: e,
                selected: e == selected,
                onTap: () => onPick(e),
              ),
          ],
        ),
      ),
    );
  }
}

/// Satu emoji di [ReactionBar]; membesar saat di-hover (web/desktop).
class _EmojiButton extends StatefulWidget {
  const _EmojiButton(
      {required this.emoji, required this.selected, required this.onTap});
  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_EmojiButton> createState() => _EmojiButtonState();
}

class _EmojiButtonState extends State<_EmojiButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 46,
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          transform: Matrix4.identity()
            ..translateByDouble(0.0, _hover ? -3.0 : 0.0, 0.0, 1.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.selected ? Colors.white.withValues(alpha: .18) : null,
          ),
          alignment: Alignment.center,
          child: AnimatedScale(
            scale: _hover ? 1.2 : 1,
            duration: const Duration(milliseconds: 120),
            child: Text(widget.emoji, style: const TextStyle(fontSize: 30)),
          ),
        ),
      ),
    );
  }
}
