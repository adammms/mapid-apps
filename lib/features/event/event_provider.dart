import 'package:flutter/foundation.dart';

import 'package:mapid_apps/data/event_data.dart';

/// Sumber data event + status join, dipakai bersama oleh Maps, Community,
/// Notifikasi, dan halaman Detail Event supaya status join selalu sama.
class EventProvider extends ChangeNotifier {
  final Map<String, EventInfo> _events = {
    for (final e in EventData.seeds()) e.id: e,
  };

  /// Event berdasarkan id (lihat konstanta di [EventData]).
  EventInfo byId(String id) => _events[id]!;

  /// Mengambil event dari data kartu; dibuat sekali lalu disimpan, jadi
  /// membuka kartu yang sama dua kali memberi objek (dan status join) sama.
  EventInfo resolve({
    required String title,
    required String image,
    required String date,
    String status = EventStatus.upcoming,
    String people = '100+',
  }) {
    return _events.putIfAbsent(
      EventData.idFromTitle(title),
      () => EventData.fromListing(
          title: title,
          image: image,
          date: date,
          status: status,
          people: people),
    );
  }

  void join(EventInfo event) {
    event.joined = true;
    notifyListeners();
  }

  void cancelJoin(EventInfo event) {
    event.joined = false;
    notifyListeners();
  }

  /// Dipanggil setelah reaksi/komentar event berubah.
  void refresh() => notifyListeners();
}
