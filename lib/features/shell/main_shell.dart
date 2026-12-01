import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import 'package:mapid_apps/features/community/my_community_page.dart';
import 'package:mapid_apps/features/home/home_page.dart';
import 'package:mapid_apps/features/maps/maps_page.dart';
import 'package:mapid_apps/features/shell/coming_soon_page.dart';
import 'package:mapid_apps/features/shell/floating_nav_bar.dart';
import 'package:mapid_apps/features/shell/shell_provider.dart';

/// Kerangka utama: isi tab + navbar melayang di bawah.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _homeScroll = ScrollController();

  late final List<Widget> _pages = [
    HomePage(scrollController: _homeScroll),
    const MapsPage(),
    const ComingSoonPage(
        title: 'Mission',
        message:
            'Selesaikan mission & survey untuk dapat reward. Segera hadir.'),
    const MyCommunityPage(),
    const ComingSoonPage(
        title: 'Profile', message: 'Halaman profil kamu segera hadir.'),
  ];

  @override
  void dispose() {
    _homeScroll.dispose();
    super.dispose();
  }

  void _onTap(int i) {
    final shell = context.read<ShellProvider>();
    if (i == shell.tab && i == ShellTab.home && _homeScroll.hasClients) {
      _homeScroll.animateTo(0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic);
      return;
    }
    shell.goTo(i);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    final index = context.watch<ShellProvider>().tab;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          IndexedStack(index: index, children: _pages),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottom > 0 ? bottom : 24,
            child: Center(
              child: FittedBox(
                child: FloatingNavBar(index: index, onTap: _onTap),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
