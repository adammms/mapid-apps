import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/data/community_data.dart';

/// Avatar bulat community: foto aset, foto dari galeri, atau inisial gradien.
class CommunityCircleAvatar extends StatelessWidget {
  const CommunityCircleAvatar(this.c, {super.key, this.size = 41});

  final CommunityInfo c;
  final double size;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (c.avatarBytes != null) {
      child = Image.memory(c.avatarBytes!, fit: BoxFit.cover);
    } else if (c.avatar != null) {
      child = Image.asset(AppAssets.image(c.avatar!), fit: BoxFit.cover);
    } else {
      child = DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: c.gradient,
          ),
        ),
        child: Center(
          child: Text(c.initials,
              style: AppText.figtree(size * .32,
                  weight: FontWeight.w700, color: Colors.white)),
        ),
      );
    }
    return ClipOval(child: SizedBox(width: size, height: size, child: child));
  }
}

/// Gambar cover community.
class CommunityCover extends StatelessWidget {
  const CommunityCover(this.c, {super.key, required this.height});
  final CommunityInfo c;
  final double height;

  @override
  Widget build(BuildContext context) {
    return c.coverBytes != null
        ? Image.memory(c.coverBytes!,
            height: height, width: double.infinity, fit: BoxFit.cover)
        : Image.asset(AppAssets.image(c.cover),
            height: height, width: double.infinity, fit: BoxFit.cover);
  }
}
