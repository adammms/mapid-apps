import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/features/activity/activity_routes.dart';
import 'package:mapid_apps/features/home/home_provider.dart';
import 'package:mapid_apps/shared/activity/activity.dart';
import 'package:mapid_apps/shared/sheets/reactions_sheet.dart';
import 'package:mapid_apps/shared/sheets/share_dialog.dart';

/// Satu activity di feed Home.
///
/// Post yang di-pin ([Post.pinned]) diberi garis biru di sisi kiri.
class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: post.pinned
          ? const EdgeInsets.fromLTRB(28, 25, 25, 40)
          : const EdgeInsets.fromLTRB(20, 27, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostAuthorHeader(
            author: post.author,
            date: post.date,
            avatarSize: post.author.initials != null ? 37 : 35,
            trailing: _HeaderActions(post: post),
          ),
          const SizedBox(height: 16),
          _TitleAndDescription(post: post),
          if (post.media != null) ...[
            const SizedBox(height: 34),
            _Media(post: post),
          ],
          const SizedBox(height: 24),
          _ActionBar(post: post),
          const SizedBox(height: 20),
          _PostKudos(post: post),
        ],
      ),
    );

    if (!post.pinned) return content;
    return Stack(
      children: [
        content,
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: Container(width: 8, color: AppColors.blue),
        ),
      ],
    );
  }
}

/// Ikon gembok (post private) + menu ⋯.
class _HeaderActions extends StatelessWidget {
  const _HeaderActions({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (post.locked) ...[
          const Tooltip(
            message: 'Postingan private',
            child: AppIcon(AppIcons.lock, size: 20),
          ),
          const SizedBox(width: 10),
        ],
        ReportMenuButton(activityTitle: post.title),
      ],
    );
  }
}

class _TitleAndDescription extends StatelessWidget {
  const _TitleAndDescription({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openActivityDetail(context, post),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              post.title,
              style: AppText.figtree(16,
                  weight: post.pinned ? FontWeight.w700 : FontWeight.w600,
                  letterSpacing: -.32),
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                style: AppText.figtree(12, letterSpacing: -.36),
                children: [
                  TextSpan(text: post.description),
                  if (post.boldAmount != null)
                    TextSpan(
                        text: post.boldAmount,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Foto activity; ketuk untuk membuka layar penuh.
class _Media extends StatelessWidget {
  const _Media({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final image = post.media!;
    return GestureDetector(
      onTap: () => openImageViewer(context, image, title: post.title),
      child: Hero(
        tag: 'img-$image-${post.title}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.asset(
            AppAssets.image(image),
            height: 216,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

/// Reaksi + jumlahnya, komentar, dan share.
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final home = context.read<HomeProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          ReactionButton(
            selected: post.myReaction,
            onPick: (emoji) => home.toggleReaction(post, emoji),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => _showReactions(context, post),
            child: Text('${post.reactionCount}',
                style: AppText.figtree(16,
                    weight: FontWeight.w700, letterSpacing: -.32)),
          ),
          const SizedBox(width: 16),
          CommentCountButton(
            comments: post.comments,
            hideWhenZero: post.hideZeroComments,
            onChanged: home.refresh,
          ),
          const Spacer(),
          Pressable(
            onTap: () => showShareDialog(context, post),
            child: const AppIcon(AppIcons.share),
          ),
        ],
      ),
    );
  }
}

/// "You and N person like this" / "and N person like this".
class _PostKudos extends StatelessWidget {
  const _PostKudos({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final total = post.reactionCount;
    final mine = post.myReaction != null;
    final others = mine ? total - 1 : (total - 3).clamp(0, total);
    return KudosRow(
      boldPrefix: mine ? 'You' : null,
      text: '${mine ? ' and' : 'and'} $others person like this',
      onTap: () => _showReactions(context, post),
    );
  }
}

void _showReactions(BuildContext context, Post post) => showReactionsSheet(
      context,
      id: post.id,
      breakdown: post.reactionBreakdown,
      mine: post.myReaction,
    );
