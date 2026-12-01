import 'package:flutter/material.dart';

import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/features/activity/activity_detail_page.dart';
import 'package:mapid_apps/features/activity/activity_location_page.dart';

/// Navigasi ke layar-layar activity (dibuka di atas navbar melayang).
void openActivityDetail(BuildContext context, Post post) =>
    _push(context, ActivityDetailPage(post: post));

void openActivityLocation(BuildContext context, Post post) =>
    _push(context, ActivityLocationPage(post: post));

void _push(BuildContext context, Widget page) {
  Navigator.of(context, rootNavigator: true)
      .push(MaterialPageRoute(builder: (_) => page));
}
