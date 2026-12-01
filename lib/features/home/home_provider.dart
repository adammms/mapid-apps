import 'package:flutter/foundation.dart';

import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/models.dart';

/// State untuk feed Home: community aktif, reaksi, komentar, join.
class HomeProvider extends ChangeNotifier {
  final List<Community> communities = DummyData.communities();
  int _index = 0;

  Community get current => communities[_index];
  int get currentIndex => _index;

  void selectCommunity(String key) {
    final i = communities.indexWhere((c) => c.key == key);
    if (i >= 0 && i != _index) {
      _index = i;
      notifyListeners();
    }
  }

  void toggleReaction(Post post, String emoji) {
    post.myReaction = post.myReaction == emoji ? null : emoji;
    notifyListeners();
  }

  void toggleJoin() {
    current.joinPending = !current.joinPending;
    notifyListeners();
  }

  /// Dipanggil setelah komentar berubah supaya jumlah komentar ter-update.
  void refresh() => notifyListeners();
}
