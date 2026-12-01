import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';

/// Label "Step 1/2" di header.
class StepChip extends StatelessWidget {
  const StepChip({super.key, required this.step, required this.of});
  final int step;
  final int of;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text('Step $step/$of',
          style: AppText.figtree(11, weight: FontWeight.w600)),
    );
  }
}

/// Grid foto yang dipilih (100×100) + kotak "+" untuk menambah.
class PhotoPickerGrid extends StatelessWidget {
  const PhotoPickerGrid({
    super.key,
    required this.photos,
    required this.maxPhotos,
    required this.onAdd,
    required this.onRemove,
    this.highlightAdd = false,
  });

  final List<Uint8List> photos;
  final int maxPhotos;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  /// Beri warna merah pada kotak "+" (foto wajib tapi belum ada).
  final bool highlightAdd;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final (i, bytes) in photos.indexed)
          _Thumbnail(bytes: bytes, onRemove: () => onRemove(i)),
        if (photos.length < maxPhotos)
          Semantics(
            button: true,
            label: 'Tambah foto',
            child: GestureDetector(
              onTap: onAdd,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: highlightAdd ? const Color(0xFFFFF5F5) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: highlightAdd ? AppColors.red : AppColors.muted,
                      width: 1.5),
                ),
                child: const Center(child: AppIcon(AppIcons.plus, size: 20)),
              ),
            ),
          ),
      ],
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.bytes, required this.onRemove});
  final Uint8List bytes;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child:
                Image.memory(bytes, width: 100, height: 100, fit: BoxFit.cover),
          ),
          Positioned(
            right: -6,
            top: -6,
            child: Semantics(
              button: true,
              label: 'Hapus foto',
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                      color: AppColors.ink, shape: BoxShape.circle),
                  child: Center(
                    child: Text('×',
                        style: AppText.figtree(14,
                            weight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Peta kecil; ketuk untuk memindahkan pin lokasi.
class LocationPickerMap extends StatelessWidget {
  const LocationPickerMap({
    super.key,
    required this.pin,
    required this.onPinMoved,
  });

  /// Posisi pin dalam fraksi (0–1) lebar & tinggi peta.
  final Offset pin;
  final ValueChanged<Offset> onPinMoved;

  static const _height = 320.0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: _height,
        child: LayoutBuilder(builder: (context, box) {
          return GestureDetector(
            onTapDown: (d) => onPinMoved(Offset(
              d.localPosition.dx / box.maxWidth,
              d.localPosition.dy / box.maxHeight,
            )),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(AppAssets.image('locmap'), fit: BoxFit.cover),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  left: pin.dx * box.maxWidth - 11,
                  top: pin.dy * box.maxHeight - 26,
                  child: const _MapPin(),
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: GestureDetector(
                    onTap: () => Toast.show(
                        context, 'Ketuk peta untuk memindahkan pin lokasi'),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                      child: const Center(
                          child: AppIcon(AppIcons.expand, size: 16)),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/// Pin berbentuk tetesan hitam dengan titik putih.
class _MapPin extends StatelessWidget {
  const _MapPin();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.785, // -45°
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(11),
            topRight: Radius.circular(11),
            bottomRight: Radius.circular(11),
          ),
          boxShadow: [
            BoxShadow(
                color: AppColors.ink.withValues(alpha: .18), spreadRadius: 4),
          ],
        ),
        child: Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

/// Kartu "Send Notification" dengan saklar.
class NotifyMembersToggle extends StatelessWidget {
  const NotifyMembersToggle(
      {super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
                color: AppColors.ink, shape: BoxShape.circle),
            child: const Center(
                child:
                    AppIcon(AppIcons.bellSolid, size: 16, color: Colors.white)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Send Notification',
                    style: AppText.figtree(15, weight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text('Every member will get notification',
                    style: AppText.figtree(12)),
              ],
            ),
          ),
          AppSwitch(
              value: value,
              onChanged: onChanged,
              semanticLabel: 'Send notification'),
        ],
      ),
    );
  }
}

/// Tombol bawah form: "Save as Draft" (abu) dan tombol utama (hitam).
class FormFooter extends StatelessWidget {
  const FormFooter({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    required this.onDraft,
  });

  final String primaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onDraft;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(24, 18, 24, 18 + bottom),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: onDraft,
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.border,
                  foregroundColor: AppColors.ink,
                  side: const BorderSide(color: AppColors.muted),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AppIcon(AppIcons.draft, size: 18),
                    const SizedBox(width: 8),
                    // Mengecil otomatis di layar sempit agar tidak terpotong.
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Save as Draft',
                            style:
                                AppText.figtree(15, weight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(child: PrimaryButton(label: primaryLabel, onTap: onPrimary)),
        ],
      ),
    );
  }
}
