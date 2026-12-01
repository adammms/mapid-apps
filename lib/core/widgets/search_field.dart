import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';
import 'package:mapid_apps/core/theme/app_text.dart';
import 'package:mapid_apps/core/widgets/app_icon.dart';
import 'package:mapid_apps/core/widgets/circle_icon_button.dart';

/// Kolom pencarian berbentuk pil dengan ikon kaca pembesar dan tombol hapus.
///
/// Tombol hapus (x) otomatis muncul saat [controller] berisi teks.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.height = 48,
  });

  final TextEditingController controller;
  final String hint;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.only(left: 16, right: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Row(
        children: [
          const AppIcon(AppIcons.search, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: autofocus,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: AppText.figtree(16),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: AppText.figtree(16, color: AppColors.muted),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, __) => value.text.isEmpty
                ? const SizedBox.shrink()
                : GestureDetector(
                    onTap: () {
                      controller.clear();
                      onChanged?.call('');
                    },
                    child: const AppIcon(AppIcons.clear,
                        size: 18, color: Color(0xFFD4D4D4)),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Baris atas halaman pencarian: tombol kembali + [SearchField].
class SearchHeader extends StatelessWidget {
  const SearchHeader({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        children: [
          CircleIconButton(
            icon: AppIcons.back,
            semanticLabel: 'Kembali',
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SearchField(
              controller: controller,
              hint: hint,
              autofocus: true,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
            ),
          ),
        ],
      ),
    );
  }
}
