import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/models.dart';

/// Foto-foto activity yang bisa digeser, dengan tombol pindah ke tampilan
/// peta lokasi dan titik indikator di bawahnya.
///
/// Posisi foto & mode peta disimpan di [Post.slide] dan [Post.showMap]
/// supaya tetap sama saat kartu di-rebuild.
class ActivityMediaCarousel extends StatefulWidget {
  const ActivityMediaCarousel({
    super.key,
    required this.post,
    this.height = 216,
    this.onMapTap,
    this.showMapToggle = true,
    this.showCounter = false,
  });

  final Post post;
  final double height;

  /// Tampilkan saklar foto | peta di pojok kanan atas.
  final bool showMapToggle;

  /// Tampilkan penghitung "1/3" (dipakai di Detail Activity).
  final bool showCounter;

  /// Dipanggil saat peta ditekan (mis. membuka halaman lokasi).
  final VoidCallback? onMapTap;

  @override
  State<ActivityMediaCarousel> createState() => _ActivityMediaCarouselState();
}

class _ActivityMediaCarouselState extends State<ActivityMediaCarousel> {
  late PageController _pages = PageController(initialPage: widget.post.slide);

  Post get _post => widget.post;
  late final List<ImageProvider> _photos = _post.photos;

  bool get _hasPhotos => _photos.isNotEmpty;
  bool get _showingMap =>
      (widget.showMapToggle && _post.showMap) || !_hasPhotos;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _showPhotos() {
    if (!_post.showMap) return;
    // PageView lama sudah dibuang, jadi buat controller baru di slide terakhir.
    final old = _pages;
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    setState(() {
      _pages = PageController(initialPage: _post.slide);
      _post.showMap = false;
    });
  }

  void _showMap() => setState(() => _post.showMap = true);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _showingMap ? _buildMap() : _buildPhotos(),
                ),
                if (widget.showCounter && !_showingMap && _photos.length > 1)
                  Positioned(
                    right: 12,
                    top: 12,
                    child:
                        _Counter(text: '${_post.slide + 1}/${_photos.length}'),
                  ),
                if (_hasPhotos && widget.showMapToggle)
                  Positioned(
                    right: 16,
                    top: 20,
                    child: _ViewToggle(
                      showingMap: _showingMap,
                      onPhotos: _showPhotos,
                      onMap: _showMap,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (!_showingMap && _photos.length > 1)
          _PageDots(count: _photos.length, current: _post.slide)
        else
          const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildMap() => GestureDetector(
        key: const ValueKey('map'),
        onTap: widget.onMapTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(AppAssets.image(_post.mapImage), fit: BoxFit.cover),
            const Center(child: LocationDot()),
          ],
        ),
      );

  Widget _buildPhotos() => PageView.builder(
        key: const ValueKey('photos'),
        controller: _pages,
        itemCount: _post.gallery.length,
        onPageChanged: (i) => setState(() => _post.slide = i),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () =>
              openImageViewer(context, _post.gallery[i], title: _post.title),
          child:
              Image.asset(AppAssets.image(_post.gallery[i]), fit: BoxFit.cover),
        ),
      );
}

/// Penanda posisi foto, mis. "2/4".
class _Counter extends StatelessWidget {
  const _Counter({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text,
          style: AppText.figtree(11,
              weight: FontWeight.w600, color: Colors.white)),
    );
  }
}

/// Saklar putih kecil: ikon foto | ikon peta.
class _ViewToggle extends StatelessWidget {
  const _ViewToggle({
    required this.showingMap,
    required this.onPhotos,
    required this.onMap,
  });

  final bool showingMap;
  final VoidCallback onPhotos;
  final VoidCallback onMap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          _option(AppIcons.image, 'Lihat foto', !showingMap, onPhotos),
          const SizedBox(width: 4),
          _option(AppIcons.mapFold, 'Lihat peta', showingMap, onMap),
        ],
      ),
    );
  }

  Widget _option(AppIcons icon, String label, bool on, VoidCallback onTap) {
    return Semantics(
      button: true,
      label: label,
      selected: on,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? AppColors.ink : Colors.transparent,
          ),
          child: Center(
            child: AppIcon(icon,
                size: 16, color: on ? Colors.white : AppColors.ink),
          ),
        ),
      ),
    );
  }
}

/// Titik-titik penanda foto ke-berapa yang sedang tampil.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});
  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: i == current ? 14 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == current ? AppColors.ink : const Color(0xFFC4C4C4),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
      ),
    );
  }
}

/// Titik biru penanda lokasi di atas peta.
class LocationDot extends StatelessWidget {
  const LocationDot({super.key});

  static const _blue = Color(0xFF2F80ED);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: _blue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(color: _blue.withValues(alpha: .22), spreadRadius: 7),
          BoxShadow(
              color: Colors.black.withValues(alpha: .3),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
    );
  }
}
