import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/data/models.dart';

/// Avatar bulat: foto jika ada, kalau tidak inisial dengan gradien.
class Avatar extends StatelessWidget {
  const Avatar(this.person, {super.key, this.size = 35});

  final Person person;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (person.image != null) {
      return ClipOval(
        child: Image.asset(
          AppAssets.image(person.image!),
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    final g = person.gradient ?? const [Color(0xFFE48100), Colors.black];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Meniru `linear-gradient(180deg, a, b 300%)` di prototype.
          colors: [g[0], Color.lerp(g[0], g[1], 0.33)!],
        ),
      ),
      child: Text(
        person.shortInitials,
        style: AppText.figtree(
          (size * .38).roundToDouble(),
          weight: FontWeight.w600,
          color: Colors.white,
          letterSpacing: -.02 * size * .38,
        ),
      ),
    );
  }
}

/// Avatar kotak membulat untuk community (inisial + gradien 135°).
class CommunityAvatar extends StatelessWidget {
  const CommunityAvatar({
    super.key,
    required this.initials,
    required this.gradient,
    this.size = 44,
    this.radius = 14,
  });

  final String initials;
  final List<Color> gradient;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
      ),
      child: Text(
        initials,
        style: AppText.figtree(size * .34,
            weight: FontWeight.w700, color: Colors.white),
      ),
    );
  }
}
