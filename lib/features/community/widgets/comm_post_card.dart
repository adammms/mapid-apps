import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/features/activity/activity_routes.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/shared/activity/activity.dart';
import 'package:mapid_apps/shared/sheets/reactions_sheet.dart';
import 'package:mapid_apps/shared/sheets/share_dialog.dart';

/// Activity di halaman community: carousel foto + toggle peta.
class CommPostCard extends StatelessWidget {
  const CommPostCard({super.key, required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 28, 18, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostAuthorHeader(
            author: post.author,
            date: post.date,
            avatarSize: 36,
            trailing: ReportMenuButton(activityTitle: post.title),
          ),
          _TitleAndDescription(post: post),
          const SizedBox(height: 18),
          ActivityMediaCarousel(
            post: post,
            onMapTap: () => openActivityLocation(context, post),
          ),
          const SizedBox(height: 14),
          _ActionBar(post: post),
          _CommunityKudos(post: post),
        ],
      ),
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
      child: Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(post.title,
                style: AppText.figtree(18, weight: FontWeight.w600)),
            const SizedBox(height: 12),
            Text(post.description,
                style: AppText.figtree(12, letterSpacing: -.36)),
          ],
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final community = context.read<CommunityProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          ReactionButton(
            selected: post.myReaction,
            onPick: (emoji) => community.toggleReaction(post, emoji),
          ),
          const SizedBox(width: 16),
          CommentCountButton(
              comments: post.comments, onChanged: community.refresh),
          const Spacer(),
          Pressable(
            onTap: () => showShareDialog(context, post),
            child: const AppIcon(AppIcons.upload, size: 22),
          ),
        ],
      ),
    );
  }
}

/// Di halaman community kalimatnya "… people reaction this".
class _CommunityKudos extends StatelessWidget {
  const _CommunityKudos({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final total = post.reactionCount;
    if (total == 0) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(4, 18, 4, 0),
        child: Text('Belum ada reaksi',
            style: AppText.openSans(13,
                weight: FontWeight.w300, color: AppColors.muted)),
      );
    }
    final mine = post.myReaction != null;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: KudosRow(
        boldPrefix: mine ? 'You' : null,
        text: mine
            ? '${total > 1 ? ' and ${total - 1} people' : ''} reaction this'
            : 'Monalisa and ${total - 1} people reaction this',
        onTap: () => showReactionsSheet(context,
            id: post.id,
            breakdown: post.reactionBreakdown,
            mine: post.myReaction),
      ),
    );
  }
}
