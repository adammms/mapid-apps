import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/utils/image_picking.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/features/community/community_provider.dart';

/// Form "New Community": gambar, nama, deskripsi → layar berhasil.
class NewCommunityPage extends StatefulWidget {
  const NewCommunityPage({super.key});

  @override
  State<NewCommunityPage> createState() => _NewCommunityPageState();
}

class _NewCommunityPageState extends State<NewCommunityPage> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  Uint8List? _image;
  String? _createdName;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
    _desc.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  bool get _valid =>
      _image != null &&
      _name.text.trim().isNotEmpty &&
      _desc.text.trim().isNotEmpty;

  Future<void> _pick() async {
    final bytes = await pickImageBytes(context);
    if (bytes != null) setState(() => _image = bytes);
  }

  void _submit() {
    final name = _name.text.trim();
    context.read<CommunityProvider>().create(name, _desc.text.trim(), _image!);
    FocusScope.of(context).unfocus();
    setState(() => _createdName = name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _createdName != null ? _done() : _form(),
        ),
      ),
    );
  }

  Widget _done() {
    return Padding(
      key: const ValueKey('done'),
      padding: const EdgeInsets.fromLTRB(30, 100, 30, 40),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                  image: MemoryImage(_image!), fit: BoxFit.cover),
              boxShadow: [
                const BoxShadow(color: Colors.white, spreadRadius: 6),
                BoxShadow(
                    color: Colors.black.withValues(alpha: .15),
                    blurRadius: 30,
                    offset: const Offset(0, 10)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Community Berhasil Dibuat!',
              textAlign: TextAlign.center,
              style: AppText.figtree(20, weight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              style: AppText.figtree(15, height: 1.45),
              children: [
                TextSpan(
                    text: _createdName,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const TextSpan(
                    text:
                        ' sudah siap. Undang teman-temanmu untuk bergabung dan mulai berbagi activity.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Lihat My Community',
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _form() {
    return Column(
      key: const ValueKey('form'),
      children: [
        const PageHeader(title: 'New Community'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 30),
            children: [
              GestureDetector(
                onTap: _pick,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 190,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: _image != null
                            ? AppColors.ink
                            : const Color(0xFFC9C9C9),
                        width: 1.5),
                    image: _image != null
                        ? DecorationImage(
                            image: MemoryImage(_image!), fit: BoxFit.cover)
                        : null,
                  ),
                  child: _image != null
                      ? Align(
                          alignment: Alignment.bottomRight,
                          child: Container(
                            margin: const EdgeInsets.all(12),
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                                color: AppColors.ink, shape: BoxShape.circle),
                            child: const Center(
                                child: AppIcon(AppIcons.cameraSmall,
                                    size: 16, color: Colors.white)),
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const AppIcon(AppIcons.image,
                                size: 34, color: AppColors.muted),
                            const SizedBox(height: 6),
                            Text('Upload Gambar',
                                style: AppText.figtree(15,
                                    weight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            Text('JPG atau PNG, maks. 5 MB',
                                style: AppText.figtree(12,
                                    color: AppColors.muted)),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),
              LabeledTextField(
                label: 'Community Name',
                controller: _name,
                maxLength: 40,
                hint: 'Contoh: Jakarta Keras',
                required: true,
              ),
              const SizedBox(height: 20),
              LabeledTextField(
                label: 'Community Description',
                controller: _desc,
                maxLength: 200,
                lines: 4,
                hint: 'Ceritakan tentang community kamu',
                required: true,
              ),
              const SizedBox(height: 28),
              PrimaryButton(label: 'Continue', onTap: _valid ? _submit : null),
            ],
          ),
        ),
      ],
    );
  }
}
