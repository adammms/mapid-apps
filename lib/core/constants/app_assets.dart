/// Lokasi file aset gambar. Pakai helper ini alih-alih menulis path manual,
/// supaya kalau folder aset pindah cukup diubah di satu tempat.
class AppAssets {
  AppAssets._();

  static const _dir = 'assets/images';

  /// Gambar `.webp` di `assets/images/`, mis. `AppAssets.image('map')`.
  static String image(String name) => '$_dir/$name.webp';

  /// Gambar `.png` di `assets/images/`.
  static String png(String name) => '$_dir/$name.png';
}
