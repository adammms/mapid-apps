import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/community_routes.dart';
import 'package:mapid_apps/features/community/widgets/community_avatar.dart';

/// Mencari di antara community yang sudah diikuti.
class CommunitySearchPage extends StatefulWidget {
  const CommunitySearchPage({super.key});

  @override
  State<CommunitySearchPage> createState() => _CommunitySearchPageState();
}

class _CommunitySearchPageState extends State<CommunitySearchPage> {
  final _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.text.trim();
    final results = context
        .watch<CommunityProvider>()
        .sorted
        .where((c) => c.name.toLowerCase().contains(q.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SearchHeader(
                controller: _query, hint: 'Cari community yang kamu ikuti'),
            Expanded(
              child: results.isEmpty
                  ? ListView(children: [
                      EmptyState(
                        title: 'Community Tidak Ditemukan',
                        message: 'Kamu belum bergabung dengan community “$q”.',
                        imageSize: 220,
                      ),
                    ])
                  : ListView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.only(bottom: 30),
                      children: [
                        SectionHeader(q.isEmpty
                            ? 'Community yang kamu ikuti (${results.length})'
                            : '${results.length} community ditemukan'),
                        for (final c in results)
                          ListRow(
                            leading: CommunityCircleAvatar(c, size: 42),
                            title: Row(children: [
                              if (c.pinnedAt != null) ...[
                                const AppIcon(AppIcons.pinSolid, size: 14),
                                const SizedBox(width: 4),
                              ],
                              Flexible(
                                child: HighlightedText(c.name.toUpperCase(),
                                    query: q,
                                    maxLines: 1,
                                    style: AppText.figtree(14,
                                        weight: FontWeight.w600)),
                              ),
                            ]),
                            subtitle:
                                '${c.memberCount} Members • ${c.activityCount} Activity',
                            trailing:
                                const AppIcon(AppIcons.chevronRight, size: 18),
                            onTap: () => openCommunity(context, c),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
