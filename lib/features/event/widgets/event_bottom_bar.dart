import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';

/// Bar bawah Detail Event. Isinya tergantung status:
/// - belum join → tombol hitam "Join"
/// - sudah join → pil abu "Joined" + tombol merah "Cancel Join"
/// - event selesai → tombol abu nonaktif "Event telah selesai"
class EventBottomBar extends StatelessWidget {
  const EventBottomBar({
    super.key,
    required this.joined,
    required this.ended,
    required this.onJoin,
    required this.onCancel,
  });

  final bool joined;
  final bool ended;
  final VoidCallback onJoin;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(18, 14, 18, 14 + bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.borderSoft)),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: _content(),
      ),
    );
  }

  Widget _content() {
    if (ended) {
      return const PrimaryButton(
          key: ValueKey('ended'), label: 'Event telah selesai');
    }
    if (!joined) {
      return PrimaryButton(
          key: const ValueKey('join'), label: 'Join', onTap: onJoin);
    }
    return Row(
      key: const ValueKey('joined'),
      children: [
        Expanded(
          flex: 13,
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AppIcon(AppIcons.navCommunity, size: 16),
                const SizedBox(width: 6),
                Text('Joined',
                    style: AppText.figtree(13, weight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 7,
          child: SizedBox(
            height: 42,
            child: OutlinedButton(
              onPressed: onCancel,
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: const Color(0xFFFFF5F7),
                side: const BorderSide(color: Color(0xFFE88A9A)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    const AppIcon(AppIcons.ban, size: 15, color: AppColors.red),
                    const SizedBox(width: 6),
                    Text('Cancel Join',
                        style: AppText.figtree(13,
                            weight: FontWeight.w600, color: AppColors.red)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
