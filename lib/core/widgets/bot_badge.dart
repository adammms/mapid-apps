import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';
import 'package:mapid_apps/core/theme/app_text.dart';

/// Lencana biru kecil bertuliskan "Bot" di samping nama akun bot.
class BotBadge extends StatelessWidget {
  const BotBadge({super.key, this.large = false});
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: .3),
        border: Border.all(color: AppColors.blue, width: .5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('Bot',
          style: AppText.openSans(large ? 12 : 10,
              weight: FontWeight.w700, color: AppColors.blue)),
    );
  }
}
