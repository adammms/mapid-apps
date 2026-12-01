import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/shared/sheets/profile_sheet.dart';

/// Sheet "Reaction": daftar orang yang mereaksi, dengan tab per emoji.
Future<void> showReactionsSheet(
  BuildContext context, {
  required String id,
  required Map<String, int> breakdown,
  String? mine,
}) {
  return showAppSheet(
    context,
    builder: (_) => _ReactionsSheet(
      reactors: DummyData.reactors(id, breakdown, mine),
      emojis: [
        ...breakdown.keys,
        if (mine != null && !breakdown.containsKey(mine)) mine,
      ],
    ),
  );
}

class _ReactionsSheet extends StatefulWidget {
  const _ReactionsSheet({required this.reactors, required this.emojis});
  final List<Reactor> reactors;
  final List<String> emojis;

  @override
  State<_ReactionsSheet> createState() => _ReactionsSheetState();
}

class _ReactionsSheetState extends State<_ReactionsSheet> {
  String _tab = 'all';

  @override
  Widget build(BuildContext context) {
    final tabs = <(String, String, int)>[
      ('all', 'All', widget.reactors.length),
      for (final e in widget.emojis)
        (e, e, widget.reactors.where((r) => r.emoji == e).length),
    ];
    final list =
        widget.reactors.where((r) => _tab == 'all' || r.emoji == _tab).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SheetHandle(),
        const SheetTitle('Reaction'),
        Container(
          decoration: const BoxDecoration(
            border:
                Border(bottom: BorderSide(color: AppColors.divider, width: 2)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final t in tabs)
                  GestureDetector(
                    onTap: () => setState(() => _tab = t.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _tab == t.$1
                                ? AppColors.ink
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text.rich(TextSpan(
                        style: AppText.figtree(16,
                            weight: FontWeight.w500,
                            color:
                                _tab == t.$1 ? AppColors.ink : AppColors.muted),
                        children: [
                          TextSpan(text: '${t.$2} '),
                          TextSpan(
                              text: '${t.$3}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      )),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final r = list[i];
              return InkWell(
                onTap: () => showProfileSheet(context, r.person),
                child: SizedBox(
                  height: 58,
                  child: Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Avatar(r.person, size: 38),
                          Positioned(
                            right: -4,
                            bottom: -3,
                            child: Text(r.emoji,
                                style: const TextStyle(fontSize: 14)),
                          ),
                        ],
                      ),
                      const SizedBox(width: 10),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.person.name,
                              style:
                                  AppText.figtree(14, weight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(r.person.username,
                              style:
                                  AppText.figtree(12, color: AppColors.grey7a)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
