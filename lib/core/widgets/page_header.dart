import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';
import 'package:mapid_apps/core/theme/app_text.dart';
import 'package:mapid_apps/core/widgets/app_icon.dart';
import 'package:mapid_apps/core/widgets/circle_icon_button.dart';

/// Header halaman: tombol kembali + judul (+ [trailing] opsional).
///
/// [centerTitle] menaruh judul di tengah layar (mis. "List Member").
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.trailing,
    this.centerTitle = false,
    this.onBack,
  });

  final String title;
  final Widget? trailing;
  final bool centerTitle;

  /// Default: `Navigator.pop`.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final back = CircleIconButton(
      icon: AppIcons.back,
      semanticLabel: 'Kembali',
      onTap: onBack ?? () => Navigator.pop(context),
    );
    final titleText = Text(title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.figtree(18,
            weight: FontWeight.w700, color: AppColors.title));

    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(
          24, MediaQuery.of(context).padding.top + 8, 22, 10),
      child: SizedBox(
        height: 44,
        child: centerTitle
            ? Stack(
                alignment: Alignment.center,
                children: [
                  titleText,
                  Align(alignment: Alignment.centerLeft, child: back),
                  if (trailing != null)
                    Align(alignment: Alignment.centerRight, child: trailing),
                ],
              )
            : Row(
                children: [
                  back,
                  const SizedBox(width: 12),
                  Expanded(child: titleText),
                  if (trailing != null) trailing!,
                ],
              ),
      ),
    );
  }
}
