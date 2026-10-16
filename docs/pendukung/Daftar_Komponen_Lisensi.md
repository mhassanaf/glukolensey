# DAFTAR KOMPONEN & LISENSI PERANGKAT LUNAK

## GlukoLens — AI Diabetes Nutrition Tracker
**Versi:** 1.0.0  
**Tanggal:** 17 Agustus 2026  
**Tim:** TIM SAHATE (GEMASTIK 2026)

---

## 1. Framework & Runtime Utama

| No. | Komponen | Versi | Penerbit | Lisensi | Keterangan |
|---|---|---|---|---|---|
| 1 | **Flutter SDK** | 3.x | Google LLC | BSD 3-Clause | Framework pengembangan aplikasi mobile lintas platform |
| 2 | **Dart SDK** | ^3.11.5 | Google LLC | BSD 3-Clause | Bahasa pemrograman utama |

---

## 2. Dependensi Aplikasi (*pubspec.yaml* — dependencies)

| No. | Package | Versi | Penerbit | Lisensi | Fungsi dalam GlukoLens |
|---|---|---|---|---|---|
| 1 | **supabase_flutter** | ^2.16.0 | Supabase Inc. | MIT License | Backend-as-a-Service: autentikasi (Auth), database PostgreSQL cloud, Row Level Security (RLS) |
| 2 | **provider** | ^6.1.2 | Remi Rousselet (Flutter Team) | MIT License | State management aplikasi — mengelola AppState, NotificationSettingsProvider |
| 3 | **google_fonts** | ^6.2.1 | Google LLC | Apache License 2.0 | Tipografi — menggunakan font DM Sans untuk konsistensi desain UI |
| 4 | **google_generative_ai** | ^0.4.0 | Google LLC | Apache License 2.0 | Client resmi Google Gemini API (AI multimodal vision untuk analisis makanan) |
| 5 | **image_picker** | ^1.1.2 | Flutter Team (flutter.dev) | Apache License 2.0 | Pengambilan gambar dari kamera perangkat dan galeri foto |
| 6 | **http** | ^1.2.2 | Dart Team (dart.dev) | BSD 3-Clause | HTTP client untuk request API ke Google Gemini REST endpoint |
| 7 | **flutter_local_notifications** | ^19.2.1 | MaikuB (open-source) | BSD 3-Clause | Sistem notifikasi lokal terjadwal (pengingat makan, obat, kebiasaan) |
| 8 | **timezone** | ^0.10.1 | Timezone Contributors | MIT License | Pengelolaan zona waktu untuk penjadwalan notifikasi yang presisi |
| 9 | **camera** | ^0.11.0+2 | Flutter Team (flutter.dev) | BSD 3-Clause | Akses kamera perangkat untuk tampilan live preview di AI Food Scanner |
| 10 | **shared_preferences** | ^2.3.3 | Flutter Team (flutter.dev) | BSD 3-Clause | Penyimpanan data preferensi lokal (status onboarding, profil cache) |
| 11 | **cupertino_icons** | ^1.0.8 | Flutter Team (flutter.dev) | MIT License | Ikon gaya iOS (Cupertino) — digunakan sebagai ikon pelengkap UI |

---

## 3. Dependensi Pengembangan (*pubspec.yaml* — dev_dependencies)

| No. | Package | Versi | Penerbit | Lisensi | Fungsi |
|---|---|---|---|---|---|
| 1 | **flutter_test** | SDK | Google LLC (Flutter) | BSD 3-Clause | Framework pengujian widget dan unit test Flutter |
| 2 | **flutter_lints** | ^6.0.0 | Flutter Team | BSD 3-Clause | Aturan analisis kode statis untuk menjaga kualitas dan konsistensi kode |

---

## 4. Layanan & API Eksternal

| No. | Layanan / API | Penyedia | Model Lisensi | Keterangan Penggunaan |
|---|---|---|---|---|
| 1 | **Google Gemini API** | Google LLC | Google AI Terms of Service (Komersial — Free Tier) | Digunakan untuk analisis citra makanan (*multimodal vision*), structured JSON output, food recognition |
| 2 | **Supabase Cloud** | Supabase Inc. | Supabase Terms of Service (Free Tier — Open Source Core: Apache 2.0) | Digunakan sebagai backend: autentikasi pengguna, penyimpanan data PostgreSQL terenkripsi |
| 3 | **Google Fonts CDN** | Google LLC | SIL Open Font License (OFL) / Apache 2.0 | Mengunduh font DM Sans untuk tampilan tipografi aplikasi |
| 4 | **Google Sign-In (OAuth 2.0)** | Google LLC | Google API Terms of Service | Single Sign-On via akun Google |

---

## 5. Ringkasan Lisensi yang Digunakan

| Jenis Lisensi | Jumlah Komponen | Komponen |
|---|---|---|
| **MIT License** | 4 | supabase_flutter, provider, timezone, cupertino_icons |
| **BSD 3-Clause** | 6 | Flutter SDK, Dart SDK, http, flutter_local_notifications, camera, shared_preferences, flutter_test, flutter_lints |
| **Apache License 2.0** | 2 | google_fonts, google_generative_ai |
| **SIL Open Font License** | 1 | Google Fonts (DM Sans typeface) |
| **Google ToS (Proprietary)** | 2 | Gemini API, Supabase Cloud Service |

---

## 6. Catatan Kepatuhan Lisensi

- Seluruh dependensi *open-source* yang digunakan memiliki lisensi yang **kompatibel untuk penggunaan akademis dan kompetisi** (MIT, BSD 3-Clause, Apache 2.0).
- Tidak ada dependensi yang menggunakan lisensi **GPL (copyleft)** yang dapat membatasi distribusi.
- Penggunaan **Google Gemini API** dan **Supabase Cloud** dilakukan dalam batas **Free Tier** untuk keperluan purwarupa kompetisi GEMASTIK 2026.
- Lisensi **MIT, BSD 3-Clause, dan Apache 2.0** semuanya merupakan lisensi *permissive* yang mengizinkan penggunaan, modifikasi, dan distribusi dengan syarat mencantumkan atribusi pemilik asli.

---

## 7. Verifikasi Lisensi

Seluruh lisensi dependensi dapat diverifikasi secara mandiri melalui:
- **pub.dev** (repositori paket resmi Dart/Flutter): https://pub.dev
- **Flutter Open Source**: https://flutter.dev/docs/development/packages-and-plugins/using-packages

Perintah untuk melihat lisensi semua dependensi secara otomatis:
```bash
flutter pub deps --no-example
```
