# MAPID Apps

Aplikasi mobile MAPID (Flutter), diimplementasikan dari prototype desain
MAPID Apps. Saat ini semua data masih **dummy** (belum terhubung ke server).

## Menjalankan

```bash
flutter pub get
flutter run -d chrome      # tampil di dalam mockup HP (DevicePreview)
```

- Saat **debug**, aplikasi dibungkus `DevicePreview` (bingkai HP + toolbar
  untuk ganti device). Build **release** tampil normal tanpa bingkai.
- Font Figtree & Open Sans dibundel di `assets/google_fonts/`, jadi aplikasi
  tetap tampil benar tanpa internet.

## Test

```bash
flutter analyze
flutter test
```

## Struktur kode

Baca [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) sebelum mulai mengubah kode.
Ringkasnya:

| Folder          | Isi                                                        |
|-----------------|------------------------------------------------------------|
| `lib/core/`     | Tema, konstanta, helper, dan widget generik (tanpa model). |
| `lib/data/`     | Model data dan data dummy.                                 |
| `lib/shared/`   | Komponen yang memakai model & dipakai beberapa fitur.      |
| `lib/features/` | Satu folder per fitur: halaman, provider, widget privat.   |

## Status fitur

| Fitur                              | Status            |
|------------------------------------|-------------------|
| Home, Search, Notifikasi           | Selesai           |
| Community MAPS (peta, story)       | Selesai           |
| My Community, halaman community, chat | Selesai        |
| Detail/edit community, member, media, insight | Selesai |
| Create Activity, Detail Activity   | Selesai           |
| Event (detail, join, kalender, QR) | Selesai           |
| Mission & Survey, Profile          | Belum (`showComingSoon`) |

Cari pemanggilan `showComingSoon(` untuk melihat tombol yang halamannya belum
dibuat.
