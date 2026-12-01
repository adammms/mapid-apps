import 'package:mapid_apps/data/maps_data.dart';
import 'package:mapid_apps/data/models.dart';

/// Memilih tempat contoh untuk lokasi sebuah activity.
///
/// Data dummy belum punya koordinat asli, jadi tempat dipilih secara tetap
/// (deterministik) dari id post supaya activity yang sama selalu
/// menunjuk tempat yang sama.
Place placeForActivity(Post post) {
  final candidates = MapsData.places
      .where((p) => p.y >= 280 && p.y <= 500 && p.x >= 80 && p.x <= 330)
      .toList();
  final hash = post.id.codeUnits.fold<int>(0, (sum, c) => sum + c);
  return candidates[hash % candidates.length];
}
