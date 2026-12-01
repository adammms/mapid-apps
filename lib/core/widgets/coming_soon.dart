import 'package:flutter/material.dart';

import 'package:mapid_apps/core/widgets/toast.dart';

/// Menampilkan toast "<fitur> segera hadir" untuk tombol yang halamannya
/// belum dibuat. Cari pemanggilan fungsi ini untuk melihat fitur yang tersisa.
void showComingSoon(BuildContext context, String feature) =>
    Toast.show(context, '$feature segera hadir');
