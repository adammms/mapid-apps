import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';

/// Pin foto (activity / event) dengan ekor segitiga di bawah.
class PhotoPinMarker extends StatelessWidget {
  const PhotoPinMarker({
    super.key,
    required this.image,
    required this.selected,
    required this.onTap,
  });

  final String image;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.12 : 1,
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: 50,
          height: 57,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                        color:
                            selected ? AppColors.ink : const Color(0xFF2A2A2A),
                        spreadRadius: selected ? 2 : 1),
                    BoxShadow(
                        color: Colors.black.withValues(alpha: .25),
                        blurRadius: selected ? 16 : 10,
                        offset: const Offset(0, 4)),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Image.asset(AppAssets.image(image), fit: BoxFit.cover),
                ),
              ),
              Positioned(
                left: 21,
                bottom: 0,
                child: CustomPaint(
                    size: const Size(8, 6), painter: _TrianglePainter()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(p, Paint()..color = const Color(0xFF2A2A2A));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pin orang: label story + avatar bulat bergaris biru/hijau.
class UserPinMarker extends StatelessWidget {
  const UserPinMarker({
    super.key,
    required this.avatar,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String avatar;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: .18),
                    blurRadius: 8,
                    offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: AppText.figtree(11, weight: FontWeight.w500)),
                Text('Apr 11, 2026 · 21:40',
                    style: AppText.figtree(6, color: AppColors.muted)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF4F8FD0), width: 2.5),
              boxShadow: [
                BoxShadow(
                    color: selected ? AppColors.ink : const Color(0xFF3AA760),
                    spreadRadius: selected ? 2 : 1),
                if (selected)
                  BoxShadow(
                      color: Colors.black.withValues(alpha: .35),
                      blurRadius: 16,
                      offset: const Offset(0, 6)),
              ],
            ),
            child: ClipOval(
              child: Image.asset(AppAssets.image(avatar), fit: BoxFit.cover),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cincin berdenyut + label, menandai lokasi di peta.
class PulseRing extends StatefulWidget {
  const PulseRing({super.key, required this.label});
  final String label;

  @override
  State<PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<PulseRing>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          for (final delay in [0.0, .5])
            AnimatedBuilder(
              animation: _c,
              builder: (_, __) {
                final t = (_c.value + delay) % 1;
                return Transform.scale(
                  scale: .4 + 1.8 * t,
                  child: Opacity(
                    opacity: 1 - t,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accent.withValues(alpha: .25),
                        border: Border.all(color: AppColors.accent, width: 2),
                      ),
                    ),
                  ),
                );
              },
            ),
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
          Positioned(
            top: 100 - 58 - 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(widget.label,
                  style: AppText.figtree(12,
                      weight: FontWeight.w600, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
