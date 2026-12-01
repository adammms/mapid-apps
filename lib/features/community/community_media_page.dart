import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_content.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/features/community/community_provider.dart';

enum _MediaTab { media, links, files }

/// Foto/video, tautan, dan dokumen yang dibagikan di community.
class CommunityMediaPage extends StatefulWidget {
  const CommunityMediaPage({super.key, required this.id});
  final String id;

  @override
  State<CommunityMediaPage> createState() => _CommunityMediaPageState();
}

class _CommunityMediaPageState extends State<CommunityMediaPage> {
  _MediaTab _tab = _MediaTab.media;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CommunityProvider>().byId(widget.id);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const PageHeader(title: 'Media, Links or File'),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
            child: SegmentedControl<_MediaTab>(
              height: 40,
              segments: const [
                Segment(_MediaTab.media, 'Media'),
                Segment(_MediaTab.links, 'Links'),
                Segment(_MediaTab.files, 'File'),
              ],
              selected: _tab,
              onChanged: (t) => setState(() => _tab = t),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: KeyedSubtree(
                key: ValueKey(_tab),
                child: switch (_tab) {
                  _MediaTab.media => _MediaGrid(community: c),
                  _MediaTab.links => _LinkList(community: c),
                  _MediaTab.files => _FileList(community: c),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaGrid extends StatelessWidget {
  const _MediaGrid({required this.community});
  final CommunityInfo community;

  @override
  Widget build(BuildContext context) {
    final media = CommunityContent.mediaOf(community);
    if (media.isEmpty) {
      return _Empty(
        title: 'Belum Ada Media',
        message:
            'Foto dan video yang dibagikan di ${community.name} akan muncul di sini.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
      children: [
        Text('November 2026',
            style: AppText.figtree(13,
                weight: FontWeight.w600, color: AppColors.grey7a)),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 3,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final (i, m) in media.indexed)
              _MediaCell(
                media: m,
                onTap: () => openGalleryViewer(
                  context,
                  images: [
                    for (final x in media) AssetImage(AppAssets.image(x.image))
                  ],
                  initialIndex: i,
                  title: m.video != null ? 'Video · ${m.video}' : 'Foto',
                  subtitle: 'Dibagikan di ${community.name}',
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _MediaCell extends StatelessWidget {
  const _MediaCell({required this.media, required this.onTap});
  final SharedMedia media;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(AppAssets.image(media.image), fit: BoxFit.cover),
            if (media.video != null)
              Positioned(
                left: 6,
                bottom: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .6),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppIcon(AppIcons.play,
                          size: 9, color: Colors.white),
                      const SizedBox(width: 3),
                      Text(media.video!,
                          style: AppText.figtree(10,
                              weight: FontWeight.w600, color: Colors.white)),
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

class _LinkList extends StatelessWidget {
  const _LinkList({required this.community});
  final CommunityInfo community;

  @override
  Widget build(BuildContext context) {
    final links = CommunityContent.linksOf(community);
    if (links.isEmpty) {
      return const _Empty(
        title: 'Belum Ada Link',
        message: 'Tautan yang dibagikan member akan muncul di sini.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
      children: [
        for (final l in links)
          _ContentRow(
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF4FB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                  child:
                      AppIcon(AppIcons.link, size: 20, color: AppColors.link)),
            ),
            title: l.title,
            subtitle: l.url,
            subtitleColor: AppColors.link,
            caption: 'Dibagikan ${l.sharedBy} · ${l.date}',
            onTap: () => Toast.show(context, 'Membuka ${l.url}'),
          ),
      ],
    );
  }
}

class _FileList extends StatelessWidget {
  const _FileList({required this.community});
  final CommunityInfo community;

  @override
  Widget build(BuildContext context) {
    final files = CommunityContent.filesOf(community);
    if (files.isEmpty) {
      return const _Empty(
        title: 'Belum Ada File',
        message: 'Dokumen seperti PDF, XLSX, atau DOCX akan muncul di sini.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
      children: [
        for (final f in files)
          _ContentRow(
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: f.color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(f.extension.toUpperCase(),
                    style: AppText.figtree(10,
                        weight: FontWeight.w700, color: Colors.white)),
              ),
            ),
            title: '${f.name}.${f.extension}',
            subtitle: '${f.size} · ${f.extension.toUpperCase()}',
            trailing: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(child: AppIcon(AppIcons.download, size: 16)),
            ),
            onTap: () => Toast.show(
                context, 'Mengunduh ${f.name}.${f.extension} (${f.size})'),
          ),
      ],
    );
  }
}

/// Baris link / file: ikon, judul, keterangan, dan [trailing] opsional.
class _ContentRow extends StatelessWidget {
  const _ContentRow({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.subtitleColor = AppColors.grey7a,
    this.caption,
    this.trailing,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final Color subtitleColor;
  final String? caption;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.borderSoft)),
        ),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.figtree(14, weight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.figtree(12, color: subtitleColor)),
                  if (caption != null) ...[
                    const SizedBox(height: 3),
                    Text(caption!,
                        style: AppText.figtree(11, color: AppColors.muted)),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      EmptyState(
        title: title,
        message: message,
        imageSize: 220,
        margin: const EdgeInsets.all(18),
      ),
    ]);
  }
}
