import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mapid_apps/features/maps/widgets/map_overlays.dart';
import 'package:mapid_apps/main.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MapidApp());
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pumpAndSettle();
  }

  testWidgets('Home menampilkan feed Connected Future', (tester) async {
    await pumpApp(tester);
    expect(find.text('Connected Future'), findsOneWidget);
    expect(
        find.text('Yeeee! Ada pembayaran baru MAPID Academy'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Ganti community lewat picker', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Connected Future'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MAPID Teams'));
    await tester.pumpAndSettle();
    expect(find.text('Makan siang bareng Jumat'), findsOneWidget);
  });

  testWidgets('Buka Search dan cari orang', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Cari'));
    await tester.pumpAndSettle();
    expect(find.text('Pencarian terakhir'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'carl');
    await tester.pumpAndSettle();
    expect(find.text('Orang'), findsWidgets);
  });

  testWidgets('Buka Notifikasi dan pindah tab', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('PawPin Challenge'), findsOneWidget);
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('3 minutes ago'), findsOneWidget);
  });

  testWidgets('Buka sheet komentar', (tester) async {
    await pumpApp(tester);
    await tester.scrollUntilVisible(find.text('Morning Run'), 300);
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    expect(find.text('Comments'), findsOneWidget);
    expect(find.text('Siap grakkkks'), findsOneWidget);
  });

  testWidgets('Maps: ganti community lewat filter', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Maps'));
    await tester.pumpAndSettle();
    expect(find.text('Community Filter'), findsOneWidget);
    expect(find.text('Kuliner Legenda Bandung'), findsOneWidget);
    await tester.tap(find.text('Community Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jakarta Keras'));
    await tester.tap(find.text('Choose Community'));
    await tester.pumpAndSettle();
    expect(find.text('Car Free Day Sudirman'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Maps: buka story lalu tutup', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Maps'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(StoryPill).first);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Andi Pratama'), findsOneWidget);
    expect(find.text(' • See location ›'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    Navigator.of(tester.element(find.text('Andi Pratama'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Community Filter'), findsOneWidget);
  });

  testWidgets('Community: pin lewat geser kartu', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('PASTEURUN'), const Offset(-150, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pin').hitTestable());
    await tester.pumpAndSettle();
    double topOf(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(topOf('PASTEURUN') < topOf('CYCLIST OP'), isTrue);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Community: buka halaman & kirim chat', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PARUNG GARIS KERAS'));
    await tester.pumpAndSettle();
    expect(find.text('Parung Garis Keras'), findsOneWidget);
    expect(find.text('Anniversary Garis Keras Parung'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Chat'));
    await tester.pumpAndSettle();
    expect(find.text('Besok jadi gowes subuh kan?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Halo semua!');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(find.text('Halo semua!'), findsOneWidget);
    expect(find.text('Mengirim…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Mengirim…'), findsNothing);
  });

  testWidgets('Community: New Community butuh gambar, nama, deskripsi',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('New Community'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Jakarta Keras');
    await tester.enterText(find.byType(TextField).at(1), 'Komunitas gowes');
    await tester.pump();
    expect(find.text('13/40'), findsOneWidget);
    // Tanpa gambar, tombol Continue tetap nonaktif.
    final btn = tester.widget<Material>(find
        .ancestor(of: find.text('Continue'), matching: find.byType(Material))
        .first);
    expect(btn.color, isNot(const Color(0xFF121212)));
  });

  Future<void> openConnectedFuture(WidgetTester tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONNECTED FUTURE'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('Community: detail → list member → cari', (tester) async {
    await openConnectedFuture(tester);
    await tester.tap(find.bySemanticsLabel('Lainnya'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Community'), findsOneWidget);
    await tester.ensureVisible(find.text('See all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.text('List Member'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('Member Tidak Ditemukan'), findsOneWidget);
  });

  testWidgets('Community: Edit menolak nama yang sudah dipakai',
      (tester) async {
    await openConnectedFuture(tester);
    await tester.tap(find.bySemanticsLabel('Lainnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'PasteuRun');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Nama ini sudah dipakai community lain'), findsOneWidget);
  });

  testWidgets('Create Activity: wajib isi nama & foto', (tester) async {
    await openConnectedFuture(tester);
    await tester.tap(find.bySemanticsLabel('Create Activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Isi Activity Name dulu ya'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Morning Run');
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Upload minimal 1 foto atau video untuk activity ini'),
        findsOneWidget);
  });

  testWidgets('Detail Activity terbuka dari judul post', (tester) async {
    await openConnectedFuture(tester);
    await tester.tap(find.text('Anniversary Garis Keras Parung').first);
    await tester.pumpAndSettle();
    expect(find.text('Detail Activity'), findsOneWidget);
    expect(find.text('Alan Sanjaya'), findsOneWidget);
  });

  Future<void> openEventNotifications(WidgetTester tester) async {
    await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Notifikasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
  }

  testWidgets('Event: join lalu batalkan dari Detail Event', (tester) async {
    await openEventNotifications(tester);
    await tester.tap(
        find.textContaining('Kopdar MAPID Space', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.text('Kopdar MAPID Space · Desember'), findsOneWidget);

    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    expect(find.text('View QR Code'), findsOneWidget);
    expect(find.text('Cancel Join'), findsOneWidget);

    await tester.tap(find.text('Cancel Join'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batalkan'));
    await tester.pumpAndSettle();
    expect(find.text('Join'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4)); // tunggu toast hilang
  });

  testWidgets('Event: notifikasi check-in membuka QR Code', (tester) async {
    await openEventNotifications(tester);
    await tester.tap(find.textContaining('check-in', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.text('Your QR Code'), findsOneWidget);
  });
}
