import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:mapid_apps/core/widgets/toast.dart';

/// Ukuran maksimal satu foto yang boleh di-upload.
const maxImageBytes = 5 * 1024 * 1024;

/// Membuka galeri dan mengembalikan isi satu foto, atau null bila batal,
/// gagal, atau melebihi [maxImageBytes] (pengguna diberi toast).
Future<Uint8List?> pickImageBytes(BuildContext context) async {
  try {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1600);
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.lengthInBytes > maxImageBytes) {
      if (context.mounted) Toast.show(context, 'Ukuran gambar maksimal 5 MB');
      return null;
    }
    return bytes;
  } catch (_) {
    if (context.mounted) Toast.show(context, 'Gagal membuka galeri');
    return null;
  }
}

/// Memilih beberapa foto sekaligus (maksimal [limit]). Foto yang terlalu
/// besar dilewati.
Future<List<Uint8List>> pickMultipleImageBytes(
    BuildContext context, int limit) async {
  try {
    final files = await ImagePicker().pickMultiImage(maxWidth: 1600);
    final result = <Uint8List>[];
    for (final f in files.take(limit)) {
      final bytes = await f.readAsBytes();
      if (bytes.lengthInBytes <= maxImageBytes) result.add(bytes);
    }
    if (result.length < files.take(limit).length && context.mounted) {
      Toast.show(context, 'Foto di atas 5 MB tidak ditambahkan');
    }
    return result;
  } catch (_) {
    if (context.mounted) Toast.show(context, 'Gagal membuka galeri');
    return const [];
  }
}
