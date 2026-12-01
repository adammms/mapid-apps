import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/utils/image_picking.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/widgets/community_avatar.dart';

/// Form edit community: cover, avatar, nama, deskripsi, mode broadcast.
class EditCommunityPage extends StatefulWidget {
  const EditCommunityPage({super.key, required this.id});
  final String id;

  @override
  State<EditCommunityPage> createState() => _EditCommunityPageState();
}

class _EditCommunityPageState extends State<EditCommunityPage> {
  late final CommunityInfo _community =
      context.read<CommunityProvider>().byId(widget.id);
  late final _name = TextEditingController(text: _community.name);
  late final _description = TextEditingController(text: _community.description);
  late bool _broadcastOnly = _community.broadcastOnly;

  /// Foto baru yang dipilih (null = tidak diganti).
  Uint8List? _newAvatar;
  Uint8List? _newCover;

  String? _nameError;
  String? _descriptionError;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final bytes = await pickImageBytes(context);
    if (bytes != null) setState(() => _newAvatar = bytes);
  }

  Future<void> _pickCover() async {
    final bytes = await pickImageBytes(context);
    if (bytes != null) setState(() => _newCover = bytes);
  }

  /// Mengembalikan true bila semua isian valid; pesan error ditampilkan.
  bool _validate() {
    final provider = context.read<CommunityProvider>();
    final name = _name.text.trim();
    setState(() {
      _nameError = name.isEmpty
          ? 'Nama community wajib diisi'
          : provider.isNameTaken(name, except: _community)
              ? 'Nama ini sudah dipakai community lain'
              : null;
      _descriptionError =
          _description.text.trim().isEmpty ? 'Deskripsi wajib diisi' : null;
    });
    return _nameError == null && _descriptionError == null;
  }

  void _save() {
    if (!_validate()) return;
    context.read<CommunityProvider>().saveEdits(
          _community,
          name: _name.text.trim(),
          description: _description.text.trim(),
          broadcastOnly: _broadcastOnly,
          avatarBytes: _newAvatar,
          coverBytes: _newCover,
        );
    Navigator.pop(context);
    Toast.show(context, 'Perubahan community disimpan');
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _EditableCover(
            top: top,
            community: _community,
            newCover: _newCover,
            onPickCover: _pickCover,
            onSave: _save,
          ),
          Transform.translate(
            offset: const Offset(0, -38),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(30, 58, 30, 0),
                    child: Column(
                      children: [
                        LabeledTextField(
                          label: 'Nama Community',
                          controller: _name,
                          maxLength: 40,
                          showCounter: false,
                          errorText: _nameError,
                          radius: 24,
                        ),
                        const SizedBox(height: 22),
                        LabeledTextField(
                          label: 'Description',
                          controller: _description,
                          maxLength: 200,
                          lines: 5,
                          errorText: _descriptionError,
                          radius: 24,
                        ),
                        _BroadcastRow(
                          value: _broadcastOnly,
                          onChanged: (v) => setState(() => _broadcastOnly = v),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 30,
                    top: -54,
                    child: _EditableAvatar(
                      community: _community,
                      newAvatar: _newAvatar,
                      onTap: _pickAvatar,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditableCover extends StatelessWidget {
  const _EditableCover({
    required this.top,
    required this.community,
    required this.newCover,
    required this.onPickCover,
    required this.onSave,
  });

  final double top;
  final CommunityInfo community;
  final Uint8List? newCover;
  final VoidCallback onPickCover;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final shadow = [
      Shadow(color: Colors.black.withValues(alpha: .4), blurRadius: 6),
    ];
    final height = 230 + top;
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (newCover != null)
            Image.memory(newCover!, fit: BoxFit.cover)
          else
            CommunityCover(community, height: height),
          Positioned(
            left: 25,
            right: 25,
            top: top + 12,
            child: Row(
              children: [
                CircleIconButton(
                  icon: AppIcons.back,
                  borderColor: Colors.transparent,
                  semanticLabel: 'Kembali',
                  onTap: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Text('Edit Community',
                      textAlign: TextAlign.center,
                      style: AppText.figtree(16,
                              weight: FontWeight.w600, color: Colors.white)
                          .copyWith(shadows: shadow)),
                ),
                GestureDetector(
                  onTap: onSave,
                  child: Text('Save',
                      style: AppText.figtree(14,
                              weight: FontWeight.w600, color: Colors.white)
                          .copyWith(shadows: shadow)),
                ),
              ],
            ),
          ),
          Positioned(
            right: 25,
            bottom: 56,
            child: _CameraBadge(
                size: 35, label: 'Ganti cover', onTap: onPickCover),
          ),
        ],
      ),
    );
  }
}

class _EditableAvatar extends StatelessWidget {
  const _EditableAvatar({
    required this.community,
    required this.newAvatar,
    required this.onTap,
  });

  final CommunityInfo community;
  final Uint8List? newAvatar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 100,
        height: 100,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: newAvatar != null
                  ? ClipOval(
                      child: Image.memory(newAvatar!,
                          width: 92, height: 92, fit: BoxFit.cover))
                  : CommunityCircleAvatar(community, size: 92),
            ),
            Positioned(
              right: -2,
              bottom: 4,
              child:
                  _CameraBadge(size: 30, label: 'Ganti avatar', onTap: onTap),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lingkaran putih berikon kamera untuk mengganti foto.
class _CameraBadge extends StatelessWidget {
  const _CameraBadge(
      {required this.size, required this.label, required this.onTap});
  final double size;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: Center(
            child: AppIcon(AppIcons.cameraSmall,
                size: size * .5, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}

class _BroadcastRow extends StatelessWidget {
  const _BroadcastRow({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.only(top: 24, bottom: 40),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.borderSoft)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text('Only Admin can send chat (Broadcast Message)',
                style: AppText.figtree(14, weight: FontWeight.w500)),
          ),
          const SizedBox(width: 12),
          AppSwitch(
              value: value, onChanged: onChanged, semanticLabel: 'Broadcast'),
        ],
      ),
    );
  }
}
