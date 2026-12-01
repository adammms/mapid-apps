import 'package:flutter/foundation.dart';

/// Indeks tab navbar bawah. Pakai konstanta ini alih-alih angka langsung.
abstract final class ShellTab {
  static const home = 0;
  static const maps = 1;
  static const mission = 2;
  static const community = 3;
  static const profile = 4;
}

/// Menyimpan tab navbar yang sedang aktif.
class ShellProvider extends ChangeNotifier {
  int _tab = ShellTab.home;
  int get tab => _tab;

  void goTo(int tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }
}
