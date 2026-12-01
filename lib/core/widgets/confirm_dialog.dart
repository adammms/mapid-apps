import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';
import 'package:mapid_apps/core/theme/app_text.dart';

/// Dialog konfirmasi. Mengembalikan `true` bila tombol [confirmLabel]
/// ditekan. Tanpa [cancelLabel], dialog hanya punya satu tombol (info).
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .4),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(25, 24, 25, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.figtree(16, weight: FontWeight.w500)),
            const SizedBox(height: 12),
            Text(message,
                style: AppText.figtree(13,
                    color: const Color(0xFF555555), height: 1.45)),
            const SizedBox(height: 18),
            Row(
              children: [
                if (cancelLabel != null) ...[
                  Expanded(
                    child: _DialogButton(
                        label: cancelLabel,
                        onTap: () => Navigator.pop(ctx, false)),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: _DialogButton(
                    label: confirmLabel,
                    filled: destructive,
                    onTap: () => Navigator.pop(ctx, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

class _DialogButton extends StatelessWidget {
  const _DialogButton(
      {required this.label, required this.onTap, this.filled = false});
  final String label;
  final VoidCallback onTap;

  /// Merah penuh untuk aksi berbahaya (mis. "Keluar").
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.red : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: filled ? AppColors.red : AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Text(label,
                style: AppText.figtree(14,
                    weight: FontWeight.w600,
                    color: filled ? Colors.white : AppColors.ink)),
          ),
        ),
      ),
    );
  }
}
