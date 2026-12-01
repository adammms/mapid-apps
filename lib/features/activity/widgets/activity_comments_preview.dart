import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/shared/sheets/comments_sheet.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';

/// Cuplikan 2 komentar pertama + tombol "Add a comment".
/// Semua aksi membuka sheet komentar lengkap.
class ActivityCommentsPreview extends StatelessWidget {
  const ActivityCommentsPreview({
    super.key,
    required this.post,
    required this.onChanged,
  });

  final Post post;

  /// Dipanggil setelah sheet komentar ditutup.
  final VoidCallback onChanged;

  Future<void> _openComments(BuildContext context) async {
    await showCommentsSheet(context, post.comments);
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final comments = post.comments;
    return Container(
      margin: const EdgeInsets.only(top: 18),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.gap, width: 10)),
      ),
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Comments (${comments.length})',
                    style: AppText.figtree(15, weight: FontWeight.w700)),
              ),
              GestureDetector(
                onTap: () => _openComments(context),
                child: Text('Lihat semua',
                    style: AppText.figtree(13,
                        weight: FontWeight.w500, color: AppColors.grey7a)),
              ),
            ],
          ),
          if (comments.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text('Belum ada komentar',
                  style: AppText.openSans(13,
                      weight: FontWeight.w300, color: AppColors.muted)),
            )
          else
            for (final c in comments.take(2)) _CommentLine(comment: c),
          const SizedBox(height: 16),
          _AddCommentButton(onTap: () => _openComments(context)),
        ],
      ),
    );
  }
}

class _CommentLine extends StatelessWidget {
  const _CommentLine({required this.comment});
  final Comment comment;

  @override
  Widget build(BuildContext context) {
    final author = comment.isMine ? DummyData.me : comment.author;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Avatar(author, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(author.name,
                    style: AppText.figtree(13, weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(comment.sticker != null ? '[Sticker]' : comment.text,
                    style: AppText.figtree(13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddCommentButton extends StatelessWidget {
  const _AddCommentButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.field),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Avatar(DummyData.me, size: 28),
            const SizedBox(width: 10),
            Text('Add a comment',
                style: AppText.figtree(14, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
