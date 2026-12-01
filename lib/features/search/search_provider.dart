import 'package:flutter/foundation.dart';

/// Menyimpan riwayat pencarian terakhir.
class SearchProvider extends ChangeNotifier {
  final List<String> _recent = ['Morning Run', 'PasteRun', 'Jack Krauser'];
  List<String> get recent => List.unmodifiable(_recent);

  void addRecent(String q) {
    final v = q.trim();
    if (v.isEmpty) return;
    _recent
      ..remove(v)
      ..insert(0, v);
    if (_recent.length > 6) _recent.removeLast();
    notifyListeners();
  }

  void removeAt(int i) {
    _recent.removeAt(i);
    notifyListeners();
  }

  void clear() {
    _recent.clear();
    notifyListeners();
  }
}
