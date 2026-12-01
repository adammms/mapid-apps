import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';

/// Tumpukan foto pemberi reaksi + kalimat ringkasan (mis. "and 9 person
/// like this"). [boldPrefix] (mis. "You") ditulis tebal di depan [text].
class KudosRow extends StatelessWidget {
  const KudosRow({
    super.key,
    required this.text,
    required this.onTap,
    this.boldPrefix,
  });

  final String text;
  final String? boldPrefix;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            Image.asset(AppAssets.image('kudos'), width: 76, height: 28),
            const SizedBox(width: 10),
            Flexible(
              child: Text.rich(
                TextSpan(
                  style: AppText.openSans(14, weight: FontWeight.w300),
                  children: [
                    if (boldPrefix != null)
                      TextSpan(
                          text: boldPrefix,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    TextSpan(text: text),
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
