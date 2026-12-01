import 'package:flutter/material.dart';

/// Popup yang menempel ke sebuah widget (seperti menu atau bar reaksi).
///
/// [builder] menerima fungsi `toggle` untuk membuka/menutup popup.
/// [popupBuilder] menerima fungsi `hide` untuk menutupnya.
/// Tap di luar popup otomatis menutupnya.
class AnchoredPopup extends StatefulWidget {
  const AnchoredPopup({
    super.key,
    required this.builder,
    required this.popupBuilder,
    this.targetAnchor = Alignment.bottomLeft,
    this.followerAnchor = Alignment.topLeft,
    this.offset = Offset.zero,
  });

  final Widget Function(BuildContext context, VoidCallback toggle) builder;
  final Widget Function(BuildContext context, VoidCallback hide) popupBuilder;
  final Alignment targetAnchor;
  final Alignment followerAnchor;
  final Offset offset;

  @override
  State<AnchoredPopup> createState() => _AnchoredPopupState();
}

class _AnchoredPopupState extends State<AnchoredPopup> {
  final _controller = OverlayPortalController();
  final _link = LayerLink();

  void _toggle() => _controller.toggle();
  void _hide() {
    if (_controller.isShowing) _controller.hide();
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _controller,
      overlayChildBuilder: (ctx) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _hide,
              onPanDown: (_) => _hide(),
            ),
          ),
          CompositedTransformFollower(
            link: _link,
            targetAnchor: widget.targetAnchor,
            followerAnchor: widget.followerAnchor,
            offset: widget.offset,
            child: _PopIn(child: widget.popupBuilder(ctx, _hide)),
          ),
        ],
      ),
      child: CompositedTransformTarget(
        link: _link,
        child: widget.builder(context, _toggle),
      ),
    );
  }
}

/// Animasi muncul (fade + scale) untuk isi popup.
class _PopIn extends StatelessWidget {
  const _PopIn({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.scale(scale: .92 + .08 * v, child: c),
      ),
      child: child,
    );
  }
}
