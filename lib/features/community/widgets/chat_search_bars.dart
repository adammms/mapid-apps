import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';

/// Kolom "Search message" abu yang menggantikan header chat saat mencari.
class ChatSearchField extends StatelessWidget {
  const ChatSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClose,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.only(left: 16, right: 14),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          const Opacity(opacity: .5, child: AppIcon(AppIcons.search, size: 16)),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: true,
              onChanged: onChanged,
              style: AppText.figtree(16),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search message',
                hintStyle: AppText.figtree(16, color: AppColors.muted),
              ),
            ),
          ),
          GestureDetector(
            onTap: onClose,
            child: const AppIcon(AppIcons.closeSmall, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Bar bawah saat mencari: tombol hasil sebelumnya/berikutnya + keterangan.
class ChatSearchResultsBar extends StatelessWidget {
  const ChatSearchResultsBar({
    super.key,
    required this.query,
    required this.hitCount,
    required this.currentHit,
    required this.onPrevious,
    required this.onNext,
  });

  final String query;
  final int hitCount;

  /// Indeks hasil yang sedang aktif (0-based).
  final int currentHit;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  String get _label {
    if (query.isEmpty) return '';
    if (hitCount == 0) return 'No results';
    return '${currentHit + 1} of $hitCount showing results';
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      color: const Color(0xFFD6D6D6),
      padding: EdgeInsets.fromLTRB(30, 16, 30, 16 + bottom),
      child: Row(
        children: [
          _ArrowButton(up: true, enabled: currentHit > 0, onTap: onPrevious),
          const SizedBox(width: 10),
          _ArrowButton(
              up: false, enabled: currentHit < hitCount - 1, onTap: onNext),
          const SizedBox(width: 18),
          Text(_label, style: AppText.figtree(13)),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton(
      {required this.up, required this.enabled, required this.onTap});
  final bool up;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: up ? 'Hasil sebelumnya' : 'Hasil berikutnya',
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1 : .45,
          child: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            child: Center(
              child: RotatedBox(
                quarterTurns: up ? 2 : 0,
                child: const AppIcon(AppIcons.chevronDown,
                    size: 10, color: AppColors.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
