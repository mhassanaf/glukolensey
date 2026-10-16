# INDEKS DOKUMEN PENDUKUNG

## GlukoLens — AI Diabetes Nutrition Tracker
### GEMASTIK 2026 — Pengembangan Perangkat Lunak

**Tim:** TIM SAHATE  
**Anggota:** Hasan Al-Fatih · R Firaz Fawwaz Kartanagara  
**Tanggal:** 17 Agustus 2026

---

## Checklist Kelengkapan Dokumen Pendukung

| # | Dokumen | File | Status |
|---|---|---|---|
| a | **Dokumen Teknis** (Latar Belakang, Tujuan, Inovasi, Deskripsi Fitur, Screenshot) | `Dokumen_Teknis_GlukoLens.md` | ✅ Selesai |
| b & c | **Executable / URL Aplikasi** (APK Android) | `URL_Video_Demo_GlukoLens.txt` *(isi URL APK)* | ⚠️ Isi URL APK |
| d | **URL Video Demo** (format TXT) | `URL_Video_Demo_GlukoLens.txt` *(isi URL video)* | ⚠️ Isi URL Video |
| e | **Daftar Komponen & Lisensi** | `Daftar_Komponen_Lisensi.md` | ✅ Selesai |
| g | **Adopsi Lisensi** | `Adopsi_Lisensi.md` | ✅ Selesai |

---

## Struktur Folder Dokumen

```
docs/
├── pendukung/
│   ├── README_Indeks.md                  ← File ini
│   ├── Dokumen_Teknis_GlukoLens.md       ← (a) Dokumen Teknis utama
│   ├── Daftar_Komponen_Lisensi.md        ← (e) Daftar komponen & lisensi
│   ├── Adopsi_Lisensi.md                 ← (g) Adopsi lisensi MIT
│   └── URL_Video_Demo_GlukoLens.txt      ← (b,c,d) URL APK & video demo
│
├── Kebutuhan_Fungsional_GlukoLens.md     ← Spesifikasi kebutuhan fungsional (RF)
├── Perhitungan_Batas_Gula_GlukoLens.md  ← Algoritma kalkulasi gula personal
└── Proposal_GlukoLens_GEMASTIK_2026.md  ← Proposal pengembangan
```

---

## Tindakan yang Masih Diperlukan

> [!IMPORTANT]
> **Dua item berikut wajib dilengkapi sebelum pengumpulan:**

1. **Rekam & Unggah Video Demo**
   - Rekam demo lengkap aplikasi GlukoLens (durasi 5–10 menit)
   - Unggah ke YouTube (Unlisted/Public) atau Google Drive
   - Salin URL ke file `URL_Video_Demo_GlukoLens.txt`

2. **Build & Distribusikan APK**
   - Jalankan `flutter build apk --release` untuk menghasilkan APK
   - Unggah APK ke Google Drive / hosting file
   - Salin URL unduhan APK ke file `URL_Video_Demo_GlukoLens.txt`
   - Atau lampirkan file `GlukoLens_v1.0.0.apk` langsung bersama dokumen

3. **Screenshot Aplikasi** *(opsional tapi disarankan)*
   - Ambil screenshot layar-layar utama dari SS-01 hingga SS-10 (lihat Bab VI Dokumen Teknis)
   - Simpan di folder `docs/pendukung/screenshots/`
   - Screenshot ini akan memperkuat penilaian juri

---

## Ringkasan Aplikasi GlukoLens

| Aspek | Detail |
|---|---|
| **Platform** | Android (APK — minimum Android 5.0 / API 21) |
| **Framework** | Flutter 3 + Dart |
| **Backend** | Supabase (PostgreSQL + Auth) |
| **AI Engine** | Google Gemini Vision API (Multi-model fallback) |
| **Fitur Unggulan** | AI Food Scanner · Personal Sugar Limit · FINDRISC · Habit Tracker · Edukasi |
| **Lisensi** | MIT License |
| **Versi** | 1.0.0 |
