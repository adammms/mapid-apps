import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/maps_data.dart';

/// Hasil pilihan dari pencarian peta.
sealed class MapSearchResult {
  const MapSearchResult();
}

class PlaceResult extends MapSearchResult {
  const PlaceResult(this.place);
  final Place place;
}

class CommunityResult extends MapSearchResult {
  const CommunityResult(this.key);
  final String key;
}

class MissionResult extends MapSearchResult {
  const MissionResult(this.mission);
  final Mission mission;
}

/// Filter kategori hasil pencarian peta.
enum _Filter { all, place, community, mission }

class MapSearchPage extends StatefulWidget {
  const MapSearchPage({super.key});

  static Route<MapSearchResult> route() => PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (_, __, ___) => const MapSearchPage(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
      );

  @override
  State<MapSearchPage> createState() => _MapSearchPageState();
}

class _MapSearchPageState extends State<MapSearchPage> {
  final _query = TextEditingController();
  _Filter _filter = _Filter.all;

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  String get _q => _query.text.trim();

  @override
  Widget build(BuildContext context) {
    final lq = _q.toLowerCase();
    final places = MapsData.places
        .where((p) => '${p.name} ${p.category}'.toLowerCase().contains(lq))
        .toList();
    final comms = MapsData.communities
        .where((c) => c.name.toLowerCase().contains(lq))
        .toList();
    final missions = MapsData.missions
        .where((m) => '${m.title} ${m.desc}'.toLowerCase().contains(lq))
        .toList();

    final children = <Widget>[
      if ((_filter == _Filter.all || _filter == _Filter.place) &&
          places.isNotEmpty) ...[
        SectionHeader(_q.isEmpty ? 'Place terdekat' : 'Place'),
        for (final p in places.take(_filter == _Filter.place ? 20 : 4))
          ListRow(
            leading: const IconTile(AppIcon(AppIcons.pin, size: 18)),
            title: _title(p.name),
            subtitle: '${p.category} · ${p.distance}',
            onTap: () => Navigator.pop(context, PlaceResult(p)),
          ),
      ],
      if ((_filter == _Filter.all || _filter == _Filter.community) &&
          comms.isNotEmpty) ...[
        const SectionHeader('Community'),
        for (final c in comms)
          ListRow(
            leading: ClipOval(
              child: Image.asset(AppAssets.image(c.avatar),
                  width: 42, height: 42, fit: BoxFit.cover),
            ),
            title: _title(c.name),
            subtitle:
                '${c.stories.length} story · ${c.cards.length} activity & event',
            onTap: () => Navigator.pop(context, CommunityResult(c.key)),
          ),
      ],
      if ((_filter == _Filter.all || _filter == _Filter.mission) &&
          missions.isNotEmpty) ...[
        const SectionHeader('Mission'),
        for (final m in missions)
          ListRow(
            leading: const IconTile(AppIcon(AppIcons.flagOutline, size: 18)),
            title: _title(m.title),
            subtitle: '${m.desc} · ${m.reward}',
            onTap: () => Navigator.pop(context, MissionResult(m)),
          ),
      ],
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SearchHeader(
                controller: _query, hint: 'Cari place, community, mission'),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                children: [
                  for (final f in const [
                    (_Filter.all, 'Semua'),
                    (_Filter.place, 'Place'),
                    (_Filter.community, 'Community'),
                    (_Filter.mission, 'Mission'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: AppFilterChip(
                        label: f.$2,
                        selected: _filter == f.$1,
                        onTap: () => setState(() => _filter = f.$1),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: children.isEmpty
                  ? ListView(children: [
                      EmptyState(
                        title: 'Tidak Ada Hasil',
                        message: _q.isNotEmpty
                            ? 'Kami tidak menemukan hasil untuk “$_q”. Coba kata kunci lain.'
                            : 'Belum ada data di kategori ini.',
                        imageSize: 220,
                      ),
                    ])
                  : ListView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.only(bottom: 30),
                      children: children,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) => HighlightedText(text,
      query: _q,
      maxLines: 1,
      style: AppText.figtree(14, weight: FontWeight.w600));
}
