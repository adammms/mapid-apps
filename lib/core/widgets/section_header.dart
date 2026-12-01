import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_text.dart';

/// Judul kecil di atas sekelompok item (mis. "Pencarian terakhir"),
/// dengan [action] opsional di kanan.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style: AppText.figtree(15, weight: FontWeight.w700)),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}
