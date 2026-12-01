import 'package:flutter/material.dart';

import 'package:mapid_apps/data/event_data.dart';
import 'package:mapid_apps/features/event/event_detail_page.dart';

/// Membuka Detail Event di atas navbar melayang.
///
/// [showQr] langsung membuka sheet QR Code setelah halaman tampil
/// (dipakai notifikasi "check-in dengan QR Code").
void openEventDetail(BuildContext context, EventInfo event,
    {bool showQr = false}) {
  Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(
      builder: (_) =>
          EventDetailPage(eventId: event.id, showQrOnOpen: showQr)));
}
