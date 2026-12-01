import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/shared/sheets/profile_sheet.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';

/// Avatar + nama + tanggal penulis activity. Menekannya membuka profil.
/// [trailing] biasanya berisi tombol menu (⋯).
class PostAuthorHeader extends StatelessWidget {
  const PostAuthorHeader({
    super.key,
    required this.author,
    required this.date,
    this.avatarSize = 35,
    this.trailing,
  });

  final Person author;
  final String date;
  final double avatarSize;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showProfileSheet(context, author),
            child: Row(
              children: [
                Avatar(author, size: avatarSize),
                const SizedBox(width: 9),
                Flexible(child: _NameAndDate(author: author, date: date)),
              ],
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _NameAndDate extends StatelessWidget {
  const _NameAndDate({required this.author, required this.date});
  final Person author;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(author.name,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.openSans(14,
                      weight: FontWeight.w600, letterSpacing: -.28)),
            ),
            if (author.isBot) ...[
              const SizedBox(width: 4),
              const BotBadge(),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Opacity(
          opacity: .64,
          child: Text(date, style: AppText.openSans(12, letterSpacing: -.48)),
        ),
      ],
    );
  }
}
