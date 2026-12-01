import 'package:flutter/material.dart';

import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/features/community/chat_page.dart';
import 'package:mapid_apps/features/community/community_detail_page.dart';
import 'package:mapid_apps/features/community/community_insight_page.dart';
import 'package:mapid_apps/features/community/community_media_page.dart';
import 'package:mapid_apps/features/community/community_page.dart';
import 'package:mapid_apps/features/community/create_activity_page.dart';
import 'package:mapid_apps/features/community/edit_community_page.dart';
import 'package:mapid_apps/features/community/member_list_page.dart';

/// Navigasi ke layar-layar community.
///
/// Semua halaman dibuka di root navigator supaya tampil di atas navbar
/// melayang. Halaman menerima `id` (bukan objek) agar selalu membaca data
/// terbaru dari `CommunityProvider`.

void openCommunity(BuildContext context, CommunityInfo c) =>
    _push(context, CommunityPage(id: c.id));

void openChat(BuildContext context, CommunityInfo c) =>
    _push(context, ChatPage(id: c.id));

void openCommunityDetail(BuildContext context, CommunityInfo c) =>
    _push(context, CommunityDetailPage(id: c.id));

void openEditCommunity(BuildContext context, CommunityInfo c) =>
    _push(context, EditCommunityPage(id: c.id));

void openMemberList(BuildContext context, CommunityInfo c) =>
    _push(context, MemberListPage(id: c.id));

void openCommunityMedia(BuildContext context, CommunityInfo c) =>
    _push(context, CommunityMediaPage(id: c.id));

void openCommunityInsight(BuildContext context, CommunityInfo c) =>
    _push(context, CommunityInsightPage(id: c.id));

void openCreateActivity(BuildContext context, CommunityInfo c) =>
    _push(context, CreateActivityPage(communityId: c.id));

void _push(BuildContext context, Widget page) {
  Navigator.of(context, rootNavigator: true)
      .push(MaterialPageRoute(builder: (_) => page));
}
