import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/utils/image_picking.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/models.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/widgets/create_activity_widgets.dart';

/// Form membuat activity baru dalam 2 langkah:
/// 1. Nama, deskripsi, foto.   2. Lokasi, visibilitas, notifikasi.
class CreateActivityPage extends StatefulWidget {
  const CreateActivityPage({super.key, required this.communityId});
  final String communityId;

  @override
  State<CreateActivityPage> createState() => _CreateActivityPageState();
}

class _CreateActivityPageState extends State<CreateActivityPage> {
  static const _maxPhotos = 6;

  final _name = TextEditingController();
  final _description = TextEditingController();
  final List<Uint8List> _photos = [];

  bool _onSecondStep = false;
  String? _error;
  bool _isPrivate = false;
  bool _notifyMembers = false;

  /// Posisi pin di peta, dalam fraksi lebar/tinggi peta (0–1).
  Offset _pin = const Offset(.52, .46);

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _addPhotos() async {
    final picked =
        await pickMultipleImageBytes(context, _maxPhotos - _photos.length);
    if (picked.isEmpty) return;
    setState(() {
      _photos.addAll(picked);
      _error = null;
    });
  }

  void _goToSecondStep() {
    String? error;
    if (_name.text.trim().isEmpty) {
      error = 'Isi Activity Name dulu ya';
    } else if (_photos.isEmpty) {
      error = 'Upload minimal 1 foto atau video untuk activity ini';
    }
    setState(() {
      _error = error;
      if (error == null) _onSecondStep = true;
    });
  }

  void _saveDraft() {
    Navigator.pop(context);
    Toast.show(context, 'Activity disimpan ke draft');
  }

  void _post() {
    final provider = context.read<CommunityProvider>();
    final CommunityInfo community = provider.byId(widget.communityId);
    provider.addActivity(
      community,
      Post(
        id: 'u${DateTime.now().millisecondsSinceEpoch}',
        author: DummyData.me,
        date: 'Just now',
        title: _name.text.trim(),
        description: _description.text.trim(),
        uploads: List.of(_photos),
        gallery: const [],
        isPrivate: _isPrivate,
        baseReactions: 0,
        reactionBreakdown: const {},
      ),
    );
    Navigator.pop(context);
    Toast.show(
        context,
        _notifyMembers
            ? 'Activity diposting · notifikasi dikirim ke member'
            : 'Activity diposting');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Tombol kembali di langkah 2 kembali ke langkah 1, bukan keluar.
      canPop: !_onSecondStep,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _onSecondStep = false);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        body: Column(
          children: [
            PageHeader(
              title: 'New Activity',
              trailing: StepChip(step: _onSecondStep ? 2 : 1, of: 2),
              onBack: () => _onSecondStep
                  ? setState(() => _onSecondStep = false)
                  : Navigator.pop(context),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _onSecondStep ? _buildStepTwo() : _buildStepOne(),
              ),
            ),
            FormFooter(
              primaryLabel: _onSecondStep ? 'Post' : 'Next',
              onPrimary: _onSecondStep ? _post : _goToSecondStep,
              onDraft: _saveDraft,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepOne() {
    final needsPhoto =
        _error != null && _photos.isEmpty && _name.text.trim().isNotEmpty;
    return ListView(
      key: const ValueKey('step1'),
      padding: const EdgeInsets.fromLTRB(19, 20, 19, 30),
      children: [
        LabeledTextField(
          label: 'Activity Name',
          controller: _name,
          maxLength: 60,
          hint: 'e.g Morning Run',
          showCounter: false,
          radius: 16,
        ),
        const SizedBox(height: 22),
        LabeledTextField(
          label: 'Description',
          controller: _description,
          maxLength: 500,
          lines: 6,
          hint: 'How was it? Add some details...',
          showCounter: false,
          radius: 16,
        ),
        const SizedBox(height: 22),
        Text.rich(TextSpan(
          style: AppText.figtree(14, weight: FontWeight.w500),
          children: const [
            TextSpan(text: 'Media'),
            TextSpan(text: '*', style: TextStyle(color: AppColors.red)),
          ],
        )),
        const SizedBox(height: 2),
        Text('Minimal 1 foto atau video',
            style: AppText.figtree(12, color: AppColors.grey7a)),
        const SizedBox(height: 12),
        PhotoPickerGrid(
          photos: _photos,
          maxPhotos: _maxPhotos,
          highlightAdd: needsPhoto,
          onAdd: _addPhotos,
          onRemove: (i) => setState(() => _photos.removeAt(i)),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(_error!,
                style: AppText.figtree(13,
                    weight: FontWeight.w500, color: AppColors.red)),
          ),
      ],
    );
  }

  Widget _buildStepTwo() {
    return ListView(
      key: const ValueKey('step2'),
      padding: const EdgeInsets.fromLTRB(19, 20, 19, 30),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinePillButton(
            label: '← Previous',
            borderColor: AppColors.ink,
            fontSize: 12,
            onTap: () => setState(() => _onSecondStep = false),
          ),
        ),
        const SizedBox(height: 22),
        Text('Location', style: AppText.figtree(14, weight: FontWeight.w500)),
        const SizedBox(height: 12),
        LocationPickerMap(
          pin: _pin,
          onPinMoved: (p) => setState(() => _pin = p),
        ),
        const SizedBox(height: 22),
        Text('Visibility', style: AppText.figtree(14, weight: FontWeight.w500)),
        const SizedBox(height: 12),
        SegmentedControl<bool>(
          dark: true,
          segments: const [
            Segment(false, 'Public', icon: AppIcons.globe),
            Segment(true, 'Private', icon: AppIcons.lockSmall),
          ],
          selected: _isPrivate,
          onChanged: (v) => setState(() => _isPrivate = v),
        ),
        const SizedBox(height: 22),
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 22),
        NotifyMembersToggle(
          value: _notifyMembers,
          onChanged: (v) => setState(() => _notifyMembers = v),
        ),
      ],
    );
  }
}
