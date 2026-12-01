import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/event_data.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';

/// Sheet "Your QR Code": tiket masuk event yang ditunjukkan ke panitia.
/// QR berisi [EventInfo.ticketCode] dan bisa dipindai sungguhan.
Future<void> showQrTicketSheet(BuildContext context, EventInfo event) {
  return showAppSheet<void>(
    context,
    builder: (_) => _QrTicket(event: event),
  );
}

class _QrTicket extends StatelessWidget {
  const _QrTicket({required this.event});
  final EventInfo event;

  @override
  Widget build(BuildContext context) {
    const me = DummyData.me;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(30, 0, 30, 30),
      child: Column(
        children: [
          const SheetHandle(),
          const SheetTitle('Your QR Code'),
          const _StaffHint(),
          const SizedBox(height: 40),
          Container(
            width: 265,
            height: 270,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Semantics(
              label: 'QR Code tiket ${event.title}',
              image: true,
              child: QrImageView(
                data: event.ticketCode,
                size: 220,
                padding: EdgeInsets.zero,
                eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square, color: AppColors.ink),
                dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppColors.ink),
              ),
            ),
          ),
          const SizedBox(height: 50),
          Row(
            children: [
              const Avatar(me, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Text(me.name,
                    style: AppText.figtree(15, weight: FontWeight.w600)),
              ),
              Image.asset(AppAssets.png('community_badge'),
                  height: 26, semanticLabel: 'Community'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pil kuning "ⓘ Show this QR code to the event staff to get in."
class _StaffHint extends StatelessWidget {
  const _StaffHint();

  @override
  Widget build(BuildContext context) {
    final style = AppText.figtree(12, color: const Color(0xFF555555));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9EA),
        border: Border.all(color: const Color(0xFFE2C77A)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(AppIcons.info, size: 15, color: Color(0xFF555555)),
          const SizedBox(width: 6),
          Flexible(
            child: Text.rich(
              TextSpan(style: style, children: [
                const TextSpan(text: 'Show this '),
                TextSpan(
                    text: 'QR code',
                    style: style.copyWith(
                        fontWeight: FontWeight.w700, color: AppColors.ink)),
                const TextSpan(text: ' to the event staff to get in.'),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
