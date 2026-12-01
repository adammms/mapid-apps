import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';

/// Halaman sementara untuk tab yang belum diimplementasikan.
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key, required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, 140),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(AppAssets.image('astro'), width: 200),
                const SizedBox(height: 18),
                Text(title,
                    style: AppText.figtree(22, weight: FontWeight.w700)),
                const SizedBox(height: 10),
                Text(message,
                    textAlign: TextAlign.center,
                    style: AppText.figtree(15,
                        color: AppColors.grey7a, height: 1.4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
