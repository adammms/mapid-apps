# Arsitektur MAPID Apps

Dokumen ini menjelaskan cara kode disusun dan aturan yang dipakai, supaya
developer baru bisa langsung menemukan dan mengubah sesuatu tanpa bingung.

## 1. Lapisan folder

```
lib/
├── main.dart          Titik masuk: DevicePreview, Provider, MaterialApp
├── core/              Generik — TIDAK boleh import data/, shared/, features/
│   ├── constants/     AppAssets (path gambar)
│   ├── theme/         AppColors, AppText, AppTheme  → import theme.dart
│   ├── utils/         Helper non-UI (mis. pilih foto dari galeri)
│   └── widgets/       Tombol, kolom cari, sheet, dialog, toast…  → import widgets.dart
├── data/              Model (Post, Person, CommunityInfo…) + data dummy
├── shared/            Komponen ber-model yang dipakai >1 fitur
│   ├── activity/      Bagian kartu post: header, reaksi, komentar, carousel
│   ├── event/         Cover, label status & baris info event
│   ├── sheets/        Sheet komentar, reaksi, profil, report, share
│   └── widgets/       Avatar, panel sticker/emoji
└── features/          Satu folder per fitur
    ├── shell/         Navbar melayang + tab (ShellProvider, ShellTab)
    ├── home/          Feed Home
    ├── search/        Pencarian global
    ├── notifications/ Notifikasi & campaign
    ├── maps/          Community MAPS: peta, story, filter, cari tempat
    ├── community/     My Community, halaman community, chat, detail, edit…
    ├── activity/      Detail activity & lokasi (dibuka dari banyak fitur)
    └── event/         Detail event, join, kalender, QR tiket (EventProvider)
```

**Arah dependensi** (boleh import ke kanan, tidak ke kiri):

```
features  →  shared  →  data  →  core
```

Satu pengecualian yang disengaja: `features/activity` membaca provider
Home & Community untuk memperbarui feed setelah reaksi/komentar berubah.

## 2. Isi sebuah folder fitur

```
features/community/
├── community_provider.dart   State + aksi (ChangeNotifier)
├── community_routes.dart     Fungsi navigasi: openCommunity(), openChat()…
├── community_actions.dart    Aksi kecil lintas halaman (mis. shareCommunity)
├── *_page.dart               Satu file = satu layar
└── widgets/                  Widget yang hanya dipakai fitur ini
```

Aturan:

- **Satu layar per file**, nama berakhiran `_page.dart`.
- File di atas ±300 baris → pecah bagian-bagiannya ke `widgets/`.
- Bagian kecil di dalam satu layar ditulis sebagai *private widget*
  (`class _Header extends StatelessWidget`), bukan method `_buildX()` yang
  panjang. Method `_buildX()` boleh untuk percabangan sederhana.
- Navigasi selalu lewat fungsi di `*_routes.dart`, jangan `Navigator.push`
  langsung dari dalam widget. Halaman menerima **id**, bukan objek, agar
  selalu membaca data terbaru dari provider.

## 3. State management

Memakai **Provider + ChangeNotifier** (didaftarkan di `main.dart`):

| Provider               | Tanggung jawab                                  |
|------------------------|-------------------------------------------------|
| `ShellProvider`        | Tab navbar aktif (`ShellTab.home`, `.maps`, …)  |
| `HomeProvider`         | Feed Home, community terpilih, reaksi, join     |
| `SearchProvider`       | Riwayat pencarian                               |
| `NotificationProvider` | Daftar notifikasi & status dibaca               |
| `MapsProvider`         | Community yang difilter di peta, story dilihat  |
| `CommunityProvider`    | Community yang diikuti, chat, member, edit      |
| `EventProvider`        | Data event & status join (sinkron di semua layar) |

- Baca sekali (mis. di `onTap`): `context.read<X>()`.
- Rebuild saat berubah: `context.watch<X>()`.
- Objek `Post` untuk community MAPID **sama** di Home dan Community, jadi
  reaksi/komentar otomatis sinkron di kedua tempat.
- Event selalu diambil lewat `EventProvider.resolve(...)` / `byId(...)`, jadi
  join dari sheet peta langsung terlihat di Detail Event dan sebaliknya.
  Buka halamannya dengan `openEventDetail(context, event)`.

## 4. Widget bersama — cek dulu sebelum membuat baru

| Butuh…                           | Pakai                                   |
|----------------------------------|-----------------------------------------|
| Header halaman (kembali + judul) | `PageHeader`                            |
| Kolom pencarian / header cari    | `SearchField`, `SearchHeader`           |
| Teks dengan kata dicari ditebalkan | `HighlightedText`                     |
| Baris hasil (avatar, judul, sub) | `ListRow`, `IconTile`                   |
| Judul kelompok                   | `SectionHeader`                         |
| Tombol utama / pil bergaris      | `PrimaryButton`, `OutlinePillButton`    |
| Tombol ikon bulat                | `CircleIconButton`                      |
| Chip filter / tab pil            | `AppFilterChip`, `SegmentedControl`     |
| Kolom isian berlabel + counter   | `LabeledTextField`                      |
| Saklar / radio                   | `AppSwitch`, `RadioDot`                 |
| Bottom sheet                     | `showAppSheet` + `SheetHandle`, `SheetTitle` |
| Dialog konfirmasi                | `showConfirmDialog`                     |
| Menu / popup menempel            | `AnchoredPopup` + `PopupMenuCard`       |
| Daftar kosong                    | `EmptyState`                            |
| Loading feed                     | `FeedSkeleton`                          |
| Pesan singkat                    | `Toast.show`                            |
| Fitur belum dibuat               | `showComingSoon(context, 'Nama fitur')` |
| Lihat foto layar penuh           | `openGalleryViewer`, `openImageViewer`  |
| Ikon                             | `AppIcon(AppIcons.x)` (SVG dari prototype) |
| Gambar aset                      | `AppAssets.image('nama')`               |
| Pilih foto dari galeri           | `pickImageBytes`, `pickMultipleImageBytes` |
| Bagian kartu post                | `PostAuthorHeader`, `ReactionButton`, `CommentCountButton`, `ReportMenuButton`, `KudosRow`, `ActivityMediaCarousel` |

## 5. Gaya penulisan

- Import selalu bentuk `package:mapid_apps/...` (bukan relatif), urut abjad.
- Warna dari `AppColors`, teks dari `AppText.figtree(...)` /
  `AppText.openSans(...)`. Hindari `Color(0x…)` baru di layar; tambahkan ke
  `AppColors` bila dipakai lebih dari sekali.
- Komentar dokumentasi (`///`) dalam Bahasa Indonesia untuk setiap class
  dan fungsi publik: jelaskan **apa** dan **kenapa**, bukan mengulang kode.
- Hindari angka ajaib: beri nama (`static const _maxPhotos = 6;`,
  `ShellTab.maps`, `MemberRole.admin`).
- Tombol ikon tanpa teks diberi `Semantics(label: …)` /
  `semanticLabel:` agar terbaca screen reader (dan mudah dicari di test).

## 6. Menghubungkan ke server (nanti)

Semua data saat ini berasal dari `lib/data/*_data.dart`. Langkah yang
disarankan:

1. Buat lapisan `repositories/` yang mengembalikan model yang sama.
2. Ganti isi konstruktor provider (`CommunityData.build(...)`,
   `DummyData.communities()`, …) dengan pemanggilan repository.
3. Simulasi seperti `_fakeLoadTime` dan `Timer` di `CommunityProvider.send`
   diganti dengan request sungguhan.

Layar tidak perlu diubah selama model dan nama method provider tetap.

## 7. Test

`test/widget_test.dart` berisi test alur utama (Home, Search, Notifikasi,
Maps, Community, Create Activity, Detail Activity). Jalankan
`flutter test` sebelum push. Gunakan `find.bySemanticsLabel(...)` untuk
tombol ikon.
