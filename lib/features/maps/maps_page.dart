import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/maps_data.dart';
import 'package:mapid_apps/features/notifications/notification_page.dart';
import 'package:mapid_apps/features/maps/map_search_page.dart';
import 'package:mapid_apps/features/maps/maps_provider.dart';
import 'package:mapid_apps/features/maps/sheets/map_item_sheets.dart';
import 'package:mapid_apps/features/maps/sheets/map_sheets.dart';
import 'package:mapid_apps/features/maps/story_viewer.dart';
import 'package:mapid_apps/features/maps/widgets/map_markers.dart';
import 'package:mapid_apps/features/maps/widgets/map_overlays.dart';

/// Ukuran basemap asli dari prototype; semua koordinat pin mengacu ke sini.
const _mapW = 430.0;
const _mapH = 932.0;

class MapsPage extends StatefulWidget {
  const MapsPage({super.key});

  @override
  State<MapsPage> createState() => _MapsPageState();
}

class _MapsPageState extends State<MapsPage>
    with SingleTickerProviderStateMixin {
  final _tc = TransformationController();
  late final _anim = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 450));
  Animation<Matrix4>? _camera;
  Size? _viewport;

  int? _selectedPin;
  int? _selectedUser;
  ({double x, double y, String label})? _pulse;
  Timer? _pulseTimer;

  @override
  void initState() {
    super.initState();
    _anim.addListener(() {
      if (_camera != null) _tc.value = _camera!.value;
    });
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _anim.dispose();
    _tc.dispose();
    super.dispose();
  }

  // ---------- Kamera ----------
  double _coverScale(Size s) => math.max(s.width / _mapW, s.height / _mapH);

  void _initCamera(Size s) {
    if (_viewport == s) return;
    final first = _viewport == null;
    _viewport = s;
    final k = _coverScale(s);
    final m = _matrix(k, (s.width - _mapW * k) / 2, (s.height - _mapH * k) / 2);
    if (first) {
      _tc.value = m;
    } else {
      // Ukuran layar berubah (rotasi / ganti device): atur ulang setelah frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => _tc.value = m);
    }
  }

  Matrix4 _matrix(double k, double tx, double ty) =>
      Matrix4(k, 0, 0, 0, 0, k, 0, 0, 0, 0, 1, 0, tx, ty, 0, 1);

  /// Geser peta supaya titik (x, y) ada di tengah layar.
  void _focus(double x, double y) {
    final s = _viewport;
    if (s == null) return;
    final k = _tc.value.getMaxScaleOnAxis();
    final tx = (s.width / 2 - x * k).clamp(s.width - _mapW * k, 0.0);
    final ty = (s.height * .45 - y * k).clamp(s.height - _mapH * k, 0.0);
    _camera = Matrix4Tween(begin: _tc.value, end: _matrix(k, tx, ty))
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward(from: 0);
  }

  void _showPulse(double x, double y, String label) {
    _pulseTimer?.cancel();
    setState(() => _pulse = (x: x, y: y, label: label));
    _focus(x, y);
    _pulseTimer = Timer(const Duration(milliseconds: 4200), () {
      if (mounted) setState(() => _pulse = null);
    });
  }

  // ---------- Aksi ----------
  void _applyCommunity(String key) {
    final maps = context.read<MapsProvider>();
    if (key == maps.current.key) return;
    maps.select(key);
    setState(() {
      _selectedPin = null;
      _selectedUser = null;
      _pulse = null;
    });
    Toast.show(context, 'Menampilkan community ${maps.current.name}');
  }

  Future<void> _openStory(int i) async {
    final maps = context.read<MapsProvider>();
    final c = maps.current;
    final res = await openStoryViewer(context,
        stories: c.stories, start: i, onSeen: maps.markSeen);
    if (!mounted || res == null) return;
    final u = c.users.where((u) => u.storyIndex == res.storyIndex);
    if (u.isNotEmpty) {
      _showPulse(
          u.first.x + 15, u.first.y + 60, c.stories[res.storyIndex].name);
    } else {
      Toast.show(context, 'Lokasi story ditampilkan di peta');
    }
  }

  Future<void> _openPin(int i) async {
    final c = context.read<MapsProvider>().current;
    final pin = c.pins[i];
    final card = c.cards.firstWhere(
      (k) => k.image == pin.image,
      orElse: () => MapCard(
          pin.kind == MapItemKind.activity
              ? 'Evening Walk'
              : 'Bazaar Barang Antik Menggelitik',
          pin.kind,
          '20 May 2026',
          pin.image),
    );
    setState(() => _selectedPin = i);
    await showMapItemSheet(context, card, c);
    if (mounted) setState(() => _selectedPin = null);
  }

  Future<void> _openCard(MapCard card) async {
    final c = context.read<MapsProvider>().current;
    final i = c.pins.indexWhere((p) => p.image == card.image);
    if (i >= 0) {
      setState(() => _selectedPin = i);
      _focus(c.pins[i].x + 25, c.pins[i].y + 28);
    }
    await showMapItemSheet(context, card, c);
    if (mounted) setState(() => _selectedPin = null);
  }

  Future<void> _openUser(int i) async {
    final c = context.read<MapsProvider>().current;
    setState(() => _selectedUser = i);
    await showViewStorySheet(context, c.stories[c.users[i].storyIndex]);
    if (mounted) setState(() => _selectedUser = null);
  }

  Future<void> _openSearch() async {
    final res = await Navigator.of(context).push(MapSearchPage.route());
    if (!mounted || res == null) return;
    switch (res) {
      case PlaceResult(:final place):
        _showPulse(
            place.x + 10, place.y + 10, '${place.name} · ${place.distance}');
      case CommunityResult(:final key):
        _applyCommunity(key);
      case MissionResult(:final mission):
        showComingSoon(context, 'Mission ${mission.title}');
    }
  }

  Future<void> _openFilter() async {
    final c = context.read<MapsProvider>().current;
    final key = await showCommunityFilterSheet(context, c.key);
    if (mounted && key != null) _applyCommunity(key);
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final maps = context.watch<MapsProvider>();
    final c = maps.current;
    final pad = MediaQuery.of(context).padding;
    final navBottom = pad.bottom > 0 ? pad.bottom : 24.0;
    final cardsBottom = navBottom + 96;
    final chipBottom = cardsBottom + 88 + 12;

    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      body: LayoutBuilder(builder: (context, box) {
        _initCamera(box.biggest);
        final k = _coverScale(box.biggest);
        return Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: _tc,
                constrained: false,
                minScale: k,
                maxScale: k * 3,
                boundaryMargin: EdgeInsets.zero,
                onInteractionStart: (_) => _anim.stop(),
                child: SizedBox(
                  width: _mapW,
                  height: _mapH,
                  child: _MapCanvas(
                    community: c,
                    selectedPin: _selectedPin,
                    selectedUser: _selectedUser,
                    pulse: _pulse,
                    onPin: _openPin,
                    onUser: _openUser,
                  ),
                ),
              ),
            ),
            Positioned(
              top: pad.top + 12,
              left: 30,
              right: 21,
              child: MapSearchBar(
                onSearch: _openSearch,
                onBell: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const NotificationPage())),
              ),
            ),
            Positioned(
              top: pad.top + 72,
              left: 0,
              right: 0,
              height: 60,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: ListView.separated(
                  key: ValueKey('pills-${c.key}'),
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(30, 4, 30, 12),
                  itemCount: c.stories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, i) => StoryPill(
                    story: c.stories[i],
                    seen: maps.isSeen(i),
                    onTap: () => _openStory(i),
                  ),
                ),
              ),
            ),
            Positioned(
              top: pad.top + 144,
              right: 20,
              child: MapFab(
                icon: AppIcons.layers,
                label: 'Layer peta',
                onTap: () => showComingSoon(context, 'Pilihan layer peta'),
              ),
            ),
            Positioned(
              right: 20,
              bottom: chipBottom - 3 + 60,
              child: MapFab(
                icon: AppIcons.plus,
                label: 'Tambah konten',
                onTap: () => showAddContentSheet(context),
              ),
            ),
            Positioned(
              right: 20,
              bottom: chipBottom - 3,
              child: MapFab(
                icon: AppIcons.gps,
                label: 'Lokasi saya',
                onTap: () => _showPulse(215, 420, 'Lokasi kamu'),
              ),
            ),
            Positioned(
              left: 30,
              bottom: chipBottom,
              child: CommunityFilterChip(
                label: maps.isDefault ? 'Community Filter' : c.name,
                onTap: _openFilter,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: cardsBottom,
              height: 88,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: ListView.separated(
                  key: ValueKey('cards-${c.key}'),
                  scrollDirection: Axis.horizontal,
                  physics: const _SnapPhysics(extent: 290),
                  padding: const EdgeInsets.fromLTRB(30, 6, 30, 12),
                  itemCount: c.cards.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 15),
                  itemBuilder: (_, i) => MapItemCard(
                    card: c.cards[i],
                    onTap: () => _openCard(c.cards[i]),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

/// Isi peta: basemap, POI, pin, dan cincin lokasi (koordinat 430×932).
class _MapCanvas extends StatelessWidget {
  const _MapCanvas({
    required this.community,
    required this.selectedPin,
    required this.selectedUser,
    required this.pulse,
    required this.onPin,
    required this.onUser,
  });

  final MapCommunity community;
  final int? selectedPin;
  final int? selectedUser;
  final ({double x, double y, String label})? pulse;
  final ValueChanged<int> onPin;
  final ValueChanged<int> onUser;

  @override
  Widget build(BuildContext context) {
    final c = community;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Image.asset(AppAssets.image('basemap'),
            width: _mapW, height: _mapH, fit: BoxFit.fill),
        Positioned(
            left: 5,
            top: 140,
            child: Image.asset(AppAssets.png('pois'), width: 365, height: 401)),
        Positioned(
            left: 275,
            top: 740,
            child: Image.asset(AppAssets.png('poi_kantor'),
                width: 61, height: 45)),
        for (var i = 0; i < c.pins.length; i++)
          Positioned(
            key: ValueKey('${c.key}-pin-$i'),
            left: c.pins[i].x,
            top: c.pins[i].y,
            child: _DropIn(
              delay: i * 60,
              child: PhotoPinMarker(
                image: c.pins[i].image,
                selected: selectedPin == i,
                onTap: () => onPin(i),
              ),
            ),
          ),
        for (var i = 0; i < c.users.length; i++)
          Positioned(
            key: ValueKey('${c.key}-user-$i'),
            left: c.users[i].x,
            top: c.users[i].y,
            child: _DropIn(
              delay: (c.pins.length + i) * 60,
              child: UserPinMarker(
                avatar: c.stories[c.users[i].storyIndex].avatar,
                label: c.users[i].label,
                selected: selectedUser == i,
                onTap: () => onUser(i),
              ),
            ),
          ),
        if (pulse != null)
          Positioned(
            key: ValueKey('pulse-${pulse!.label}-${pulse!.x}'),
            left: pulse!.x - 100,
            top: pulse!.y - 100,
            child: IgnorePointer(child: PulseRing(label: pulse!.label)),
          ),
      ],
    );
  }
}

/// Animasi pin "jatuh" saat community berganti.
class _DropIn extends StatelessWidget {
  const _DropIn({required this.child, this.delay = 0});
  final Widget child;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + delay),
      curve: Interval(delay / (450 + delay), 1, curve: Curves.easeOutBack),
      builder: (_, v, c) => Opacity(
        opacity: v.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, -14 * (1 - v)),
          child: Transform.scale(scale: .6 + .4 * v, child: c),
        ),
      ),
      child: child,
    );
  }
}

/// Scroll horizontal yang berhenti tepat di tiap kartu.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.extent, super.parent});
  final double extent;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(extent: extent, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
      ScrollMetrics position, double velocity) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final page = (position.pixels + velocity * .2) / extent;
    final target = (page.round() * extent)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < .5) return null;
    return ScrollSpringSimulation(
        spring, position.pixels, target.toDouble(), velocity,
        tolerance: toleranceFor(position));
  }

  @override
  bool get allowImplicitScrolling => false;
}
