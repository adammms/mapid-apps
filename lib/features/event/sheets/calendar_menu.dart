import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';

/// Pilihan simpan jadwal event ke kalender.
enum CalendarTarget { google, icsFile }

/// Kartu kecil di tengah layar: "Add to Google Calendar" dan
/// "Download file (.ics)". Mengembalikan pilihan, atau `null` bila ditutup.
Future<CalendarTarget?> showCalendarMenu(BuildContext context) {
  return showGeneralDialog<CalendarTarget>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: Colors.black.withValues(alpha: .4),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (ctx, _, __) => const _CalendarCard(),
    transitionBuilder: (_, anim, __, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
          scale: Tween(begin: .94, end: 1.0).animate(anim), child: child),
    ),
  );
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard();

  @override
  Widget build(BuildContext context) {
    Widget option(AppIcons icon, String label, CalendarTarget target) =>
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.pop(context, target),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Row(
              children: [
                AppIcon(icon, size: 22),
                const SizedBox(width: 14),
                Text(label,
                    style: AppText.figtree(14, weight: FontWeight.w500)),
              ],
            ),
          ),
        );

    return Center(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: 258,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                option(AppIcons.calendarAdd, 'Add to Google Calendar',
                    CalendarTarget.google),
                option(AppIcons.fileText, 'Download file (.ics)',
                    CalendarTarget.icsFile),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
