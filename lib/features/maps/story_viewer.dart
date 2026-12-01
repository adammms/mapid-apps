import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/maps_data.dart';

/// Hasil saat story viewer ditutup lewat "See location".
class SeeLocation {
  const SeeLocation(this.storyIndex);
  final int storyIndex;
}

/// Membuka story viewer layar penuh. Mengembalikan [SeeLocation] bila
/// pengguna menekan "See location ›".
Future<SeeLocation?> openStoryViewer(
  BuildContext context, {
  required List<Story> stories,
  required int start,
  required ValueChanged<int> onSeen,
}) {
  return Navigator.of(context, rootNavigator: true).push<SeeLocation>(
    PageRouteBuilder(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, __, ___) =>
          _StoryViewer(stories: stories, start: start, onSeen: onSeen),
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
}

class _StoryViewer extends StatefulWidget {
  const _StoryViewer(
      {required this.stories, required this.start, required this.onSeen});
  final List<Story> stories;
  final int start;
  final ValueChanged<int> onSeen;

  @override
  State<_StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<_StoryViewer>
    with SingleTickerProviderStateMixin {
  late int _user = widget.start;
  int _slide = 0;
  bool _showReport = false;
  late final AnimationController _progress =
      AnimationController(vsync: this, duration: const Duration(seconds: 5))
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) _next();
        });

  Story get _story => widget.stories[_user];

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _start() {
    final u = _user;
    // Ditunda agar tidak memicu rebuild provider di tengah proses build.
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onSeen(u));
    _showReport = false;
    _progress.forward(from: 0);
  }

  void _next() {
    setState(() {
      if (_slide < _story.slides.length - 1) {
        _slide++;
      } else if (_user < widget.stories.length - 1) {
        _user++;
        _slide = 0;
      } else {
        Navigator.of(context).pop();
        return;
      }
      _start();
    });
  }

  void _prev() {
    setState(() {
      if (_slide > 0) {
        _slide--;
      } else if (_user > 0) {
        _user--;
        _slide = widget.stories[_user].slides.length - 1;
      }
      _start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = _story;
    final slide = s.slides[_slide];
    final pad = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onLongPressStart: (_) => _progress.stop(),
        onLongPressEnd: (_) {
          if (!_showReport) _progress.forward();
        },
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) > 300) Navigator.of(context).pop();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: KeyedSubtree(
                key: ValueKey('$_user-$_slide'),
                child: slide.image != null
                    ? Image.asset(AppAssets.image(slide.image!),
                        fit: BoxFit.cover)
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: const Alignment(-.35, -1),
                            end: const Alignment(.35, 1),
                            colors: MapsData.storyBackgrounds[slide.bg],
                          ),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Text(slide.text!,
                                textAlign: TextAlign.center,
                                style: AppText.figtree(30,
                                    weight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.25)),
                          ),
                        ),
                      ),
              ),
            ),
            // Gradien atas agar header terbaca.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 160 + pad.top,
              child: const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x73000000), Colors.transparent],
                    ),
                  ),
                ),
              ),
            ),
            // Area tap kiri / kanan.
            Positioned(
              top: pad.top + 80,
              bottom: 120,
              left: 0,
              width: MediaQuery.of(context).size.width * .4,
              child: GestureDetector(
                  behavior: HitTestBehavior.translucent, onTap: _prev),
            ),
            Positioned(
              top: pad.top + 80,
              bottom: 120,
              right: 0,
              width: MediaQuery.of(context).size.width * .6,
              child: GestureDetector(
                  behavior: HitTestBehavior.translucent, onTap: _next),
            ),
            // Progress bar.
            Positioned(
              left: 29,
              right: 30,
              top: pad.top + 12,
              child: Row(
                children: [
                  for (var i = 0; i < s.slides.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: SizedBox(
                          height: 4,
                          child: AnimatedBuilder(
                            animation: _progress,
                            builder: (_, __) => LinearProgressIndicator(
                              value: i < _slide
                                  ? 1
                                  : i == _slide
                                      ? _progress.value
                                      : 0,
                              backgroundColor:
                                  Colors.white.withValues(alpha: .45),
                              valueColor:
                                  const AlwaysStoppedAnimation(Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Header.
            Positioned(
              left: 27,
              right: 22,
              top: pad.top + 30,
              child: Row(
                children: [
                  ClipOval(
                    child: Image.asset(AppAssets.image(s.avatar),
                        width: 30, height: 30, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.name,
                            style: AppText.figtree(15,
                                weight: FontWeight.w600, color: Colors.white)),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(s.time,
                                style: AppText.figtree(11,
                                    color: Colors.white.withValues(alpha: .9))),
                            if (!s.isMe)
                              GestureDetector(
                                onTap: () => Navigator.of(context)
                                    .pop(SeeLocation(_user)),
                                child: Text(' • See location ›',
                                    style: AppText.figtree(11,
                                        color: Colors.white)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!s.isMe) ...[
                    GestureDetector(
                      onTap: () {
                        _progress.stop();
                        setState(() => _showReport = true);
                      },
                      child: const AppIcon(AppIcons.moreOutline,
                          color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                  ],
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const AppIcon(AppIcons.closeCircle,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
            if (_showReport)
              Positioned(
                right: 30,
                top: pad.top + 68,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  elevation: 10,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () {
                      Toast.show(context, 'Story dilaporkan. Terima kasih!');
                      _next();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      child: Text('Report',
                          style: AppText.figtree(14,
                              weight: FontWeight.w500, color: AppColors.red)),
                    ),
                  ),
                ),
              ),
            if (s.isMe)
              Positioned(
                left: 40,
                bottom: pad.bottom + 40,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .3),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      const AppIcon(AppIcons.eye,
                          size: 18, color: Colors.white),
                      const SizedBox(width: 8),
                      Text('${s.views}',
                          style: AppText.figtree(14,
                              weight: FontWeight.w500, color: Colors.white)),
                      const SizedBox(width: 10),
                      for (final (i, a)
                          in ['a_carl', 'a_sherlina', 'a_jack'].indexed)
                        Transform.translate(
                          offset: Offset(-6.0 * i, 0),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 1.5),
                            ),
                            child: ClipOval(
                              child: Image.asset(AppAssets.image(a),
                                  width: 24, height: 24, fit: BoxFit.cover),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
