import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';
import 'package:mapid_apps/core/theme/app_text.dart';

/// Kolom isian dengan label di atas, penghitung karakter, dan pesan error.
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.maxLength,
    this.lines = 1,
    this.required = false,
    this.showCounter = true,
    this.errorText,
    this.radius = 14,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final int? maxLength;
  final int lines;

  /// Tampilkan tanda bintang merah di samping label.
  final bool required;
  final bool showCounter;
  final String? errorText;
  final double radius;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(TextSpan(
          style: AppText.figtree(14, weight: FontWeight.w600),
          children: [
            TextSpan(text: label),
            if (required)
              const TextSpan(text: '*', style: TextStyle(color: AppColors.red)),
          ],
        )),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLength: maxLength,
          minLines: lines,
          maxLines: lines,
          style: AppText.figtree(16),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: AppText.figtree(16, color: AppColors.muted),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder:
                border(errorText != null ? AppColors.red : AppColors.field),
            focusedBorder:
                border(errorText != null ? AppColors.red : AppColors.ink),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(errorText!,
                style: AppText.figtree(12,
                    weight: FontWeight.w500, color: AppColors.red)),
          ),
        if (showCounter && maxLength != null)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (_, value, __) => Text(
                    '${value.text.length}/$maxLength',
                    style: AppText.figtree(12, color: AppColors.muted)),
              ),
            ),
          ),
      ],
    );
  }
}
