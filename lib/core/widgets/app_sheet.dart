import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';
import 'package:mapid_apps/core/theme/app_text.dart';

/// Membuka bottom sheet bergaya prototype (radius atas 40, handle abu).
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool tall = false,
  bool fullBleed = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .4),
    builder: (ctx) {
      final h = MediaQuery.of(ctx).size.height;
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          constraints: BoxConstraints(maxHeight: h * (tall ? .72 : .8)),
          height: tall ? h * .62 : null,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
          ),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(top: false, child: builder(ctx)),
        ),
      );
    },
  );
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Center(
        child: Container(
          width: 50,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.handle,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 16),
      child: Text(text,
          textAlign: TextAlign.center,
          style: AppText.figtree(16, weight: FontWeight.w700)),
    );
  }
}
