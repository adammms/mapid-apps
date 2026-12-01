import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/app_text.dart';
import 'package:mapid_apps/core/widgets/app_icon.dart';
import 'package:mapid_apps/core/widgets/toast.dart';

/// Membuka satu gambar aset layar penuh (bisa di-zoom).
void openImageViewer(BuildContext context, String image, {String? title}) {
  openGalleryViewer(
    context,
    images: [AssetImage(AppAssets.image(image))],
    title: title ?? '',
  );
}

/// Membuka galeri foto layar penuh: geser antar foto, pinch / tombol zoom,
/// penghitung "1/3 Media", dan tombol unduh.
void openGalleryViewer(
  BuildContext context, {
  required List<ImageProvider> images,
  int initialIndex = 0,
  String title = '',
  String? subtitle,
}) {
  Navigator.of(context, rootNavigator: true).push(PageRouteBuilder(
    opaque: false,
    barrierColor: Colors.black,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (_, animation, __) => FadeTransition(
      opacity: animation,
      child: _GalleryViewer(
        images: images,
        initialIndex: initialIndex,
        title: title,
        subtitle: subtitle,
      ),
    ),
  ));
}

class _GalleryViewer extends StatefulWidget {
  const _GalleryViewer({
    required this.images,
    required this.initialIndex,
    required this.title,
    this.subtitle,
  });

  final List<ImageProvider> images;
  final int initialIndex;
  final String title;
  final String? subtitle;

  @override
  State<_GalleryViewer> createState() => _GalleryViewerState();
}

class _GalleryViewerState extends State<_GalleryViewer> {
  static const _minZoom = 1.0;
  static const _maxZoom = 4.0;
  static const _zoomStep = .5;

  late final _pages = PageController(initialPage: widget.initialIndex);
  final _zoom = TransformationController();
  late int _index = widget.initialIndex;

  bool get _hasMany => widget.images.length > 1;
  double get _scale => _zoom.value.getMaxScaleOnAxis();

  @override
  void initState() {
    super.initState();
    _zoom.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pages.dispose();
    _zoom.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _pages.animateToPage(index,
        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  /// Zoom ke tengah gambar dengan skala baru.
  void _setZoom(double scale) {
    final s = scale.clamp(_minZoom, _maxZoom);
    final size = MediaQuery.of(context).size;
    final dx = -(size.width / 2) * (s - 1);
    final dy = -(size.height / 2) * (s - 1);
    _zoom.value = Matrix4(s, 0, 0, 0, 0, s, 0, 0, 0, 0, 1, 0, dx, dy, 0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pages,
            // Geser antar foto hanya saat tidak sedang di-zoom.
            physics: _scale > 1.01
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            itemCount: widget.images.length,
            onPageChanged: (i) {
              _zoom.value = Matrix4.identity();
              setState(() => _index = i);
            },
            itemBuilder: (_, i) => InteractiveViewer(
              transformationController: i == _index ? _zoom : null,
              minScale: _minZoom,
              maxScale: _maxZoom,
              child: Center(child: Image(image: widget.images[i])),
            ),
          ),
          Positioned(
            left: 25,
            right: 25,
            top: pad.top + 12,
            child: _Header(
              title: widget.title,
              subtitle: widget.subtitle,
              counter: '${_index + 1}/${widget.images.length} Media',
              onBack: () => Navigator.of(context).pop(),
              onDownload: () => Toast.show(context,
                  'Gambar ${_index + 1}/${widget.images.length} diunduh'),
            ),
          ),
          if (_hasMany) ...[
            Positioned(
              left: 25,
              right: 25,
              top: pad.top + 67,
              child:
                  _ProgressBars(count: widget.images.length, current: _index),
            ),
            if (_index > 0)
              _SideArrow(left: true, onTap: () => _goTo(_index - 1)),
            if (_index < widget.images.length - 1)
              _SideArrow(left: false, onTap: () => _goTo(_index + 1)),
          ],
          Positioned(
            left: 0,
            right: 0,
            bottom: pad.bottom + 36,
            child: Center(
              child: _ZoomControls(
                percent: (_scale * 100).round(),
                onZoomOut: () => _setZoom(_scale - _zoomStep),
                onZoomIn: () => _setZoom(_scale + _zoomStep),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.counter,
    required this.onBack,
    required this.onDownload,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final String counter;
  final VoidCallback onBack;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _WhiteRoundButton(icon: AppIcons.back, label: 'Kembali', onTap: onBack),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.figtree(15,
                      weight: FontWeight.w600, color: Colors.white)),
              if (subtitle != null)
                Text(subtitle!,
                    style: AppText.figtree(12,
                        weight: FontWeight.w300,
                        color: Colors.white.withValues(alpha: .85))),
            ],
          ),
        ),
        Text(counter, style: AppText.figtree(12, color: Colors.white)),
        const SizedBox(width: 14),
        _WhiteRoundButton(
            icon: AppIcons.download, label: 'Unduh', onTap: onDownload),
      ],
    );
  }
}

class _WhiteRoundButton extends StatelessWidget {
  const _WhiteRoundButton(
      {required this.icon, required this.label, required this.onTap});
  final AppIcons icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration:
              const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: Center(child: AppIcon(icon, size: 20)),
        ),
      ),
    );
  }
}

class _ProgressBars extends StatelessWidget {
  const _ProgressBars({required this.count, required this.current});
  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: i == current
                    ? Colors.white
                    : Colors.white.withValues(alpha: .35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SideArrow extends StatelessWidget {
  const _SideArrow({required this.left, required this.onTap});
  final bool left;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left ? 25 : null,
      right: left ? null : 25,
      top: 0,
      bottom: 0,
      child: Center(
        child: Semantics(
          button: true,
          label: left ? 'Sebelumnya' : 'Berikutnya',
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .35),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: AppIcon(left ? AppIcons.back : AppIcons.chevronRight,
                    size: 18, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZoomControls extends StatelessWidget {
  const _ZoomControls({
    required this.percent,
    required this.onZoomOut,
    required this.onZoomIn,
  });

  final int percent;
  final VoidCallback onZoomOut;
  final VoidCallback onZoomIn;

  @override
  Widget build(BuildContext context) {
    Widget button(String symbol, String label, VoidCallback onTap) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .9),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(symbol,
                    style: AppText.figtree(18, weight: FontWeight.w600)),
              ),
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button('−', 'Perkecil', onZoomOut),
          SizedBox(
            width: 52,
            child: Text('$percent%',
                textAlign: TextAlign.center,
                style: AppText.figtree(12,
                    weight: FontWeight.w600, color: Colors.white)),
          ),
          button('+', 'Perbesar', onZoomIn),
        ],
      ),
    );
  }
}
