import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/maps_data.dart';

/// Sheet "View Story" saat pin orang di peta ditekan.
Future<void> showViewStorySheet(BuildContext context, Story story) {
  return showAppSheet(context, builder: (ctx) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Row(
              children: [
                const SizedBox(width: 24),
                Expanded(
                  child: Text('View Story',
                      textAlign: TextAlign.center,
                      style: AppText.figtree(18, weight: FontWeight.w700)),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: const AppIcon(AppIcons.closeCircle),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Row(
              children: [
                ClipOval(
                  child: Image.asset(AppAssets.image(story.avatar),
                      width: 50, height: 50, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(story.name,
                        style: AppText.figtree(17, weight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('Apr 11, 2026 • 21:40',
                        style: AppText.figtree(12, color: AppColors.muted)),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(25, 20, 25, 0),
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 50),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderSoft),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(story.firstText, style: AppText.figtree(14)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 12, 25, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text('This story shows unappropriate content?',
                      style: AppText.figtree(12)),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    Toast.show(context, 'Story dilaporkan. Terima kasih!');
                  },
                  child: Row(
                    children: [
                      const AppIcon(AppIcons.flagOutline,
                          size: 14, color: AppColors.red),
                      const SizedBox(width: 4),
                      Text('Report',
                          style: AppText.figtree(12,
                              weight: FontWeight.w500, color: AppColors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  });
}

/// Sheet "Choose Communities Filter". Mengembalikan key community terpilih.
Future<String?> showCommunityFilterSheet(
    BuildContext context, String currentKey) {
  return showAppSheet<String>(
    context,
    tall: true,
    builder: (_) => _FilterSheet(current: currentKey),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.current});
  final String current;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _sel = widget.current;
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _ctrl.text.trim().toLowerCase();
    final list = MapsData.communities
        .where((c) => c.name.toLowerCase().contains(q))
        .toList();

    return Column(
      children: [
        const SheetHandle(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              const SizedBox(width: 50),
              Expanded(
                child: Text('Choose Communities Filter',
                    textAlign: TextAlign.center,
                    style: AppText.figtree(16, weight: FontWeight.w700)),
              ),
              SizedBox(
                width: 50,
                child: GestureDetector(
                  onTap: () => setState(() {
                    _sel = 'cf';
                    _ctrl.clear();
                  }),
                  child: Text('Clear',
                      textAlign: TextAlign.right,
                      style: AppText.figtree(13, weight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              const AppIcon(AppIcons.search, size: 20, color: AppColors.muted),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  style: AppText.figtree(16),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'Search Community',
                    hintStyle: AppText.figtree(16, color: AppColors.muted),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: Text('Community tidak ditemukan',
                      style: AppText.figtree(14, color: AppColors.muted)))
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    for (final c in list)
                      InkWell(
                        onTap: () => setState(() => _sel = c.key),
                        child: SizedBox(
                          height: 56,
                          child: Row(
                            children: [
                              ClipOval(
                                child: Image.asset(AppAssets.image(c.avatar),
                                    width: 42, height: 42, fit: BoxFit.cover),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(c.name,
                                    style: AppText.figtree(16,
                                        weight: FontWeight.w500)),
                              ),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _sel == c.key
                                      ? AppColors.ink
                                      : Colors.transparent,
                                  border: Border.all(
                                      color: _sel == c.key
                                          ? AppColors.ink
                                          : const Color(0xFFC9C9C9),
                                      width: 1.5),
                                ),
                                child: _sel == c.key
                                    ? Center(
                                        child: Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle),
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: PrimaryButton(
            label: 'Choose Community',
            onTap: () => Navigator.pop(context, _sel),
          ),
        ),
      ],
    );
  }
}

/// Sheet "Add Content to": PIN Story / PIN Activity.
Future<void> showAddContentSheet(BuildContext context) {
  Widget option(BuildContext ctx, AppIcons icon, String label) => Pressable(
        onTap: () {
          Navigator.pop(ctx);
          showComingSoon(context, label);
        },
        child: Column(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(24),
              ),
              child:
                  Center(child: AppIcon(icon, size: 38, color: Colors.white)),
            ),
            const SizedBox(height: 14),
            Text(label, style: AppText.figtree(14)),
          ],
        ),
      );

  return showAppSheet(context, builder: (ctx) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const SizedBox(width: 24),
              Expanded(
                child: Text('Add Content to',
                    textAlign: TextAlign.center,
                    style: AppText.figtree(18, weight: FontWeight.w700)),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: const AppIcon(AppIcons.closeCircle),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Choose how you’d like to capture this moment.',
              style: AppText.figtree(12, color: const Color(0xFF555555))),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              option(ctx, AppIcons.camera, 'PIN Story'),
              const SizedBox(width: 54),
              option(ctx, AppIcons.pushpin, 'PIN Activity'),
            ],
          ),
        ],
      ),
    );
  });
}
