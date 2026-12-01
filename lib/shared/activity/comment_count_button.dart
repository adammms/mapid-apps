import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/shared/sheets/comments_sheet.dart';

/// Ikon komentar + jumlahnya. Menekannya membuka sheet komentar.
class CommentCountButton extends StatelessWidget {
  const CommentCountButton({
    super.key,
    required this.comments,
    required this.onChanged,
    this.hideWhenZero = false,
  });

  final List<Comment> comments;

  /// Dipanggil setelah sheet ditutup, untuk memperbarui jumlah komentar.
  final VoidCallback onChanged;

  /// Sembunyikan angka bila belum ada komentar (post bot di prototype).
  final bool hideWhenZero;

  @override
  Widget build(BuildContext context) {
    final count = comments.length;
    return Semantics(
      button: true,
      label: 'Komentar',
      child: Pressable(
        onTap: () async {
          await showCommentsSheet(context, comments);
          onChanged();
        },
        child: Row(
          children: [
            const AppIcon(AppIcons.comment),
            if (!(hideWhenZero && count == 0)) ...[
              const SizedBox(width: 6),
              Text('$count',
                  style: AppText.figtree(16,
                      weight: FontWeight.w700, letterSpacing: -.32)),
            ],
          ],
        ),
      ),
    );
  }
}
