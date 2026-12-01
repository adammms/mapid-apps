import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/features/activity/activity_routes.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/community_routes.dart';
import 'package:mapid_apps/features/home/home_provider.dart';
import 'package:mapid_apps/features/search/search_index.dart';
import 'package:mapid_apps/features/search/search_provider.dart';
import 'package:mapid_apps/shared/sheets/profile_sheet.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';

/// Pencarian global: activity, community, dan orang.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _query = TextEditingController();
  late final List<SearchResult> _index =
      buildSearchIndex(context.read<HomeProvider>().communities);

  /// null = semua jenis.
  SearchKind? _filter;

  static const _filters = <(SearchKind?, String)>[
    (null, 'Semua'),
    (SearchKind.activity, 'Activity'),
    (SearchKind.community, 'Community'),
    (SearchKind.user, 'Orang'),
  ];

  static const _groups = <(SearchKind, String)>[
    (SearchKind.community, 'Community'),
    (SearchKind.user, 'Orang'),
    (SearchKind.activity, 'Activity'),
  ];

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

  void _saveRecent() => context.read<SearchProvider>().addRecent(_q);

  void _open(SearchResult r) {
    _saveRecent();
    switch (r.kind) {
      case SearchKind.community:
        _openCommunity(r);
      case SearchKind.user:
        showProfileSheet(context, r.person!);
      case SearchKind.activity:
        openActivityDetail(context, r.post!);
    }
  }

  /// Community MAPID ditampilkan di feed Home; lainnya membuka halamannya.
  void _openCommunity(SearchResult r) {
    final home = context.read<HomeProvider>();
    if (home.communities.any((c) => c.key == r.key)) {
      home.selectCommunity(r.key!);
      Navigator.pop(context);
      Toast.show(context, 'Menampilkan ${r.title}');
    } else {
      openCommunity(context, context.read<CommunityProvider>().byId(r.key!));
    }
  }

  void _useQuery(String text) {
    _query.text = text;
    _query.selection = TextSelection.collapsed(offset: text.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SearchHeader(
              controller: _query,
              hint: 'Cari activity, community, orang',
              onSubmitted: (_) => _saveRecent(),
            ),
            _FilterBar(
              filters: _filters,
              selected: _filter,
              onSelected: (f) => setState(() => _filter = f),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: KeyedSubtree(
                  key: ValueKey('$_filter-$_q'),
                  child: _q.isEmpty ? _buildIdle() : _buildResults(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tampilan sebelum mengetik: riwayat & community populer.
  Widget _buildIdle() {
    final history = context.watch<SearchProvider>();
    if (history.recent.isEmpty) {
      return ListView(children: const [
        EmptyState(
          title: 'Belum Ada Pencarian',
          message: 'Cari activity, community, atau teman kamu di MAPID.',
        ),
      ]);
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 30),
      children: [
        SectionHeader(
          'Pencarian terakhir',
          action: GestureDetector(
            onTap: history.clear,
            child: Text('Hapus semua',
                style: AppText.figtree(13,
                    weight: FontWeight.w500, color: AppColors.red)),
          ),
        ),
        for (var i = 0; i < history.recent.length; i++)
          _RecentRow(
            text: history.recent[i],
            onTap: () => _useQuery(history.recent[i]),
            onRemove: () => history.removeAt(i),
          ),
        const SectionHeader('Community populer'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final name in const [
                'MAPID Space',
                'PasteRun',
                'Parung Garis Keras',
                'MAPID Catalyst',
              ])
                _PopularChip(label: name, onTap: () => _useQuery(name)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    final q = _q.toLowerCase();
    final hits = _index
        .where((r) =>
            (_filter == null || r.kind == _filter) &&
            r.searchableText.toLowerCase().contains(q))
        .toList();

    if (hits.isEmpty) {
      return ListView(children: [
        EmptyState(
          title: 'Tidak Ada Hasil',
          message:
              'Kami tidak menemukan hasil untuk “$_q”. Coba kata kunci lain.',
        ),
      ]);
    }
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(top: 4, bottom: 30),
      children: [
        for (final (kind, label) in _groups)
          if (hits.any((h) => h.kind == kind)) ...[
            SectionHeader(label),
            for (final r in hits.where((h) => h.kind == kind).take(6))
              ListRow(
                leading: _ResultLeading(r),
                title: HighlightedText(r.title,
                    query: _q,
                    maxLines: 1,
                    style: AppText.figtree(14, weight: FontWeight.w600)),
                subtitle: r.subtitle,
                onTap: () => _open(r),
              ),
          ],
      ],
    );
  }
}

/// Baris chip filter horizontal.
class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.filters,
    required this.selected,
    required this.onSelected,
  });

  final List<(SearchKind?, String)> filters;
  final SearchKind? selected;
  final ValueChanged<SearchKind?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
        children: [
          for (final (kind, label) in filters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: AppFilterChip(
                label: label,
                selected: selected == kind,
                onTap: () => onSelected(kind),
              ),
            ),
        ],
      ),
    );
  }
}

/// Avatar / thumbnail di kiri hasil pencarian, sesuai jenisnya.
class _ResultLeading extends StatelessWidget {
  const _ResultLeading(this.result);
  final SearchResult result;

  @override
  Widget build(BuildContext context) {
    final r = result;
    return switch (r.kind) {
      SearchKind.community => CommunityAvatar(
          initials: r.initials, gradient: r.gradient!, size: 42, radius: 12),
      SearchKind.user => Avatar(r.person!, size: 42),
      SearchKind.activity => ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: r.post!.media != null
              ? Image.asset(AppAssets.image(r.post!.media!),
                  width: 42, height: 42, fit: BoxFit.cover)
              : Container(width: 42, height: 42, color: AppColors.border),
        ),
    };
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow(
      {required this.text, required this.onTap, required this.onRemove});
  final String text;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            const AppIcon(AppIcons.clock, size: 18, color: AppColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Text(text, style: AppText.figtree(15)),
              ),
            ),
            GestureDetector(
              onTap: onRemove,
              child: const Opacity(
                opacity: .8,
                child:
                    AppIcon(AppIcons.clear, size: 18, color: Color(0xFFD4D4D4)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularChip extends StatelessWidget {
  const _PopularChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label, style: AppText.figtree(13, weight: FontWeight.w500)),
      ),
    );
  }
}
