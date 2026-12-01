import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/event/event_provider.dart';
import 'package:mapid_apps/features/home/home_provider.dart';
import 'package:mapid_apps/features/maps/maps_provider.dart';
import 'package:mapid_apps/features/notifications/notification_provider.dart';
import 'package:mapid_apps/features/search/search_provider.dart';
import 'package:mapid_apps/features/shell/main_shell.dart';
import 'package:mapid_apps/features/shell/shell_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Font Figtree & Open Sans dibundel di assets/google_fonts (bisa offline).
  GoogleFonts.config.allowRuntimeFetching = false;
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(
    // Mockup HP hanya aktif saat debug. Build rilis tampil normal.
    DevicePreview(
      enabled: !kReleaseMode,
      // Device yang langsung tampil saat run (bisa diganti dari toolbar).
      defaultDevice: Devices.ios.iPhone13,
      // Toolbar pengaturan device di samping. Set false untuk mockup saja.
      isToolbarVisible: true,
      builder: (_) => const MapidApp(),
    ),
  );
}

class MapidApp extends StatelessWidget {
  const MapidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => MapsProvider()),
        ChangeNotifierProvider(create: (_) => ShellProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(
            create: (ctx) => CommunityProvider(ctx.read<HomeProvider>())),
      ],
      child: MaterialApp(
        title: 'MAPID Apps',
        debugShowCheckedModeBanner: false,
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        theme: AppTheme.light(),
        home: const MainShell(),
      ),
    );
  }
}
