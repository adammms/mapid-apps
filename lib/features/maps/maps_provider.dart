import 'package:flutter/foundation.dart';

import 'package:mapid_apps/data/maps_data.dart';

/// State layar Community MAPS: community yang sedang difilter & story yang
/// sudah dilihat.
class MapsProvider extends ChangeNotifier {
  int _index = 0;
  final Set<String> _seen = {};

  MapCommunity get current => MapsData.communities[_index];
  bool get isDefault => _index == 0;

  void select(String key) {
    final i = MapsData.communities.indexWhere((c) => c.key == key);
    if (i >= 0 && i != _index) {
      _index = i;
      notifyListeners();
    }
  }

  bool isSeen(int storyIndex) => _seen.contains('${current.key}$storyIndex');

  void markSeen(int storyIndex) {
    if (_seen.add('${current.key}$storyIndex')) notifyListeners();
  }
}
