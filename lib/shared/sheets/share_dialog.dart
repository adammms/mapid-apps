import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/models.dart';

/// Kartu "Share Activity" dengan link yang bisa disalin.
Future<void> showShareDialog(BuildContext context, Post post) {
  final link =
      'https://activity.apps/${post.author.firstName.toLowerCase()}/${9000 + post.id.length * 137 + post.title.length}';
  return showShareLinkDialog(context,
      title: 'Share Activity',
      label: 'Activity Link',
      link: link,
      copiedMessage: 'Link activity disalin');
}

/// Dialog share generik: judul, (opsional) header, label, dan link.
Future<void> showShareLinkDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String link,
  required String copiedMessage,
  Widget? header,
}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: Colors.black.withValues(alpha: .4),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (ctx, _, __) => _ShareCard(
        title: title,
        label: label,
        link: link,
        copiedMessage: copiedMessage,
        header: header),
    transitionBuilder: (_, a, __, child) => FadeTransition(
      opacity: a,
      child: ScaleTransition(
        scale: Tween(begin: .95, end: 1.0)
            .animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
        child: child,
      ),
    ),
  );
}

class _ShareCard extends StatefulWidget {
  const _ShareCard({
    required this.title,
    required this.label,
    required this.link,
    required this.copiedMessage,
    this.header,
  });
  final String title;
  final String label;
  final String link;
  final String copiedMessage;
  final Widget? header;

  @override
  State<_ShareCard> createState() => _ShareCardState();
}

class _ShareCardState extends State<_ShareCard> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.link));
    if (!mounted) return;
    setState(() => _copied = true);
    Toast.show(context, widget.copiedMessage);
    await Future.delayed(const Duration(milliseconds: 1100));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(25, 24, 25, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.title,
                    style: AppText.figtree(16, weight: FontWeight.w500)),
                const SizedBox(height: 22),
                if (widget.header != null) ...[
                  widget.header!,
                  const SizedBox(height: 18),
                ],
                Text(widget.label, style: AppText.figtree(12)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(widget.link,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.figtree(12, color: AppColors.muted)),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _copied ? null : _copy,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: AppIcon(
                            _copied ? AppIcons.check : AppIcons.copy,
                            key: ValueKey(_copied),
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
