import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';

/// Banner "Yeay, kamu ikut!" yang muncul setelah pengguna join event.
class JoinedBanner extends StatelessWidget {
  const JoinedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFCBE1F0), Color(0xFFCDE5DF), Color(0xFFD3E5C6)],
        ),
        border: Border.all(color: const Color(0xFFB9D6A8)),
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.fromLTRB(26, 4, 16, 4),
      child: Row(
        children: [
          // Tepi gambar dipudarkan agar menyatu dengan latar gradasi.
          ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => const RadialGradient(
              radius: .62,
              colors: [Colors.white, Colors.white, Colors.transparent],
              stops: [0, .78, 1],
            ).createShader(rect),
            child: Image.asset(AppAssets.png('event_robot'),
                width: 88, height: 90),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: 'Yeay, ',
                        style: AppText.figtree(16,
                            weight: FontWeight.w700, color: AppColors.link)),
                    TextSpan(
                        text: 'kamu ikut!',
                        style: AppText.figtree(16,
                            weight: FontWeight.w700,
                            color: const Color(0xFF3F8F4E))),
                  ]),
                ),
                const SizedBox(height: 8),
                Text(
                    'Terima kasih telah bergabung\n& Sampai jumpa di lokasi! ✨',
                    style: AppText.figtree(12.5, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
