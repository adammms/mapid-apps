import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/widgets/member_tile.dart';

/// Daftar lengkap member community dengan pencarian.
class MemberListPage extends StatefulWidget {
  const MemberListPage({super.key, required this.id});
  final String id;

  @override
  State<MemberListPage> createState() => _MemberListPageState();
}

class _MemberListPageState extends State<MemberListPage> {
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
    final community = context.watch<CommunityProvider>().byId(widget.id);
    final q = _query.text.trim();
    final results = community.members
        .where((m) => '${m.person.name} ${m.person.username}'
            .toLowerCase()
            .contains(q.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const PageHeader(title: 'List Member', centerTitle: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 20, 30, 18),
            child: SearchField(
                controller: _query, hint: 'Search Member', height: 52),
          ),
          Expanded(
            child: results.isEmpty
                ? ListView(children: [
                    EmptyState(
                      title: 'Member Tidak Ditemukan',
                      message: 'Tidak ada member dengan nama “$q”.',
                      imageSize: 220,
                    ),
                  ])
                : ListView.builder(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(30, 0, 30, 30),
                    itemCount: results.length,
                    itemBuilder: (_, i) => MemberTile(
                      community: community,
                      member: results[i],
                      query: q,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
