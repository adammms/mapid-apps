import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';

/// Sheet "Report Activity" dengan pilihan alasan & state terkirim.
Future<void> showReportSheet(BuildContext context, String title) {
  return showAppSheet(context, builder: (_) => _ReportSheet(title: title));
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.title});
  final String title;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  static const _reasons = [
    'Spam atau promosi',
    'Konten tidak pantas',
    'Ujaran kebencian atau pelecehan',
    'Informasi palsu',
    'Lokasi tidak sesuai',
    'Lainnya',
  ];
  int? _selected;
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: _done ? _buildDone(context) : _buildForm(context),
    );
  }

  Widget _buildDone(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          const SizedBox(height: 24),
          const AppIcon(AppIcons.check, size: 56),
          const SizedBox(height: 14),
          Text('Laporan terkirim',
              style: AppText.figtree(16, weight: FontWeight.w700)),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'Terima kasih. Tim MAPID akan meninjau activity ini dalam 1×24 jam.',
              textAlign: TextAlign.center,
              style: AppText.figtree(13, color: const Color(0xFF555555)),
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(label: 'Tutup', onTap: () => Navigator.pop(context)),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          const SheetTitle('Report Activity'),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 10),
            child: Text.rich(
              TextSpan(
                style: AppText.figtree(13, color: const Color(0xFF555555)),
                children: [
                  const TextSpan(text: 'Kenapa kamu melaporkan activity '),
                  TextSpan(
                      text: widget.title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const TextSpan(text: '?'),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                for (var i = 0; i < _reasons.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selected = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: _selected == i
                                  ? AppColors.ink
                                  : AppColors.borderSoft),
                        ),
                        child: Row(
                          children: [
                            _Radio(on: _selected == i),
                            const SizedBox(width: 12),
                            Text(_reasons[i],
                                style: AppText.figtree(14,
                                    weight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (_selected == 5)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      maxLength: 200,
                      minLines: 3,
                      maxLines: 4,
                      style: AppText.figtree(16),
                      decoration: InputDecoration(
                        hintText: 'Ceritakan lebih detail (opsional)',
                        hintStyle: AppText.figtree(16, color: AppColors.muted),
                        counterText: '',
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.field),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.ink),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'Kirim Laporan',
                  onTap: _selected == null
                      ? null
                      : () => setState(() => _done = true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
            color: on ? AppColors.ink : AppColors.muted, width: on ? 5 : 1.5),
      ),
    );
  }
}
