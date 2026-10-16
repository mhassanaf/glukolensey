# DOKUMEN TEKNIS PERANGKAT LUNAK

# GlukoLens
## Platform Manajemen Diabetes & Pemantau Nutrisi Cerdas Berbasis Kecerdasan Buatan

---

| | |
|---|---|
| **Nama Perangkat Lunak** | GlukoLens — AI Diabetes Nutrition Tracker |
| **Kategori** | Aplikasi Mobile (Android) |
| **Versi** | 1.0.0 |
| **Tanggal Dokumen** | 17 Agustus 2026 |
| **Ajang Kompetisi** | GEMASTIK 2026 — Pengembangan Perangkat Lunak |
| **Tim Pengembang** | TIM SAHATE |
| **Anggota Tim** | Hasan Al-Fatih · R Firaz Fawwaz Kartanagara |
| **Platform Target** | Android 5.0 (API Level 21) ke atas |
| **Framework** | Flutter 3 (Dart) |
| **Backend** | Supabase (PostgreSQL + Auth) |

---

## BAB I — LATAR BELAKANG

### 1.1 Krisis Diabetes di Indonesia

Diabetes melitus (DM) merupakan salah satu krisis kesehatan masyarakat terbesar yang dihadapi Indonesia pada abad ke-21. Berdasarkan data **International Diabetes Federation (IDF) Atlas Edisi ke-11 tahun 2024**, Indonesia menempati **peringkat ke-5 dunia** dengan jumlah penyandang diabetes dewasa usia 20–79 tahun mencapai **20,4 juta jiwa**. Laporan **Survei Kesehatan Indonesia (SKI) 2023** yang dirilis oleh Kementerian Kesehatan Republik Indonesia menunjukkan bahwa prevalensi diabetes melitus pada penduduk usia ≥15 tahun mencapai **11,7%**, di mana lebih dari **65% kasus belum terdiagnosis** secara dini akibat minimnya kesadaran skrining mandiri di tingkat masyarakat.

Konsensus **Perkumpulan Endokrinologi Indonesia (PERKENI 2024)** dalam Pedoman Pengelolaan dan Pencegahan Diabetes Melitus Tipe 2 Dewasa di Indonesia menegaskan bahwa **Terapi Nutrisi Medis (Medical Nutrition Therapy)** merupakan pilar utama penatalaksanaan diabetes. Pasien diabetes diwajibkan untuk mengontrol asupan karbohidrat, kalori, dan khususnya gula secara presisi setiap harinya guna mencegah komplikasi akut maupun kronis seperti retinopati, neuropati, nefropati, dan penyakit kardiovaskular. Namun, sebagian besar penyandang diabetes di Indonesia mengalami kesulitan dalam menghitung kandungan nutrisi harian karena terbatasnya akses terhadap konsultasi ahli gizi profesional secara berkelanjutan.

### 1.2 Kesenjangan Teknologi yang Ada

Metode konvensional pemantauan nutrisi harian masih bergantung pada pencatatan manual menggunakan buku harian makanan (*food diary*). Metode ini tidak praktis, rentan kesalahan manusia, dan membutuhkan pengetahuan teknis mengenai komposisi gizi bahan pangan yang jarang dimiliki masyarakat awam. Meskipun **Peraturan BPOM Nomor 22 Tahun 2021** telah mewajibkan pencantuman Informasi Nilai Gizi (ING) pada produk kemasan, sebagian besar makanan yang dikonsumsi masyarakat Indonesia berupa masakan siap saji, hidangan olahan rumahan, maupun kuliner tradisional yang tidak memiliki label nutrisi resmi.

Di samping itu, rekomendasi batas konsumsi gula dari **WHO** dan **American Diabetes Association (ADA)** bersifat generik dan belum memperhitungkan variasi profil metabolik individu seperti usia, berat badan ideal, tingkat aktivitas fisik, status merokok, dan kondisi klinis spesifik. Akibatnya, pasien diabetes kesulitan menerjemahkan batasan teoritis medis tersebut menjadi ukuran porsi makanan yang konkret dan aman dalam kehidupan sehari-hari.

### 1.3 Peluang Solusi berbasis AI Vision

Perkembangan pesat teknologi kecerdasan buatan multimodal, khususnya *vision-language model* seperti **Google Gemini API**, membuka peluang baru dalam pengenalan citra pangan (*food image recognition*). Model AI ini mampu mengidentifikasi jenis makanan, memperkirakan proporsi bahan, dan menghitung kandungan gula serta kalori secara instan hanya dari satu foto kamera *smartphone*. Apabila kemampuan pemindaian visual ini dipadukan dengan rujukan resmi **Tabel Komposisi Pangan Indonesia (TKPI) Kemenkes RI** dan basis data USDA, estimasi gizi yang dihasilkan menjadi sangat adaptif dan relevan dengan pola konsumsi masyarakat Indonesia.

Didukung oleh infrastruktur **Backend-as-a-Service (BaaS) Supabase** yang menyediakan basis data PostgreSQL terenkripsi dan autentikasi aman berbasis **Row Level Security (RLS)**, pengembangan aplikasi pemantau nutrisi cerdas yang responsif dan terjangkau kini dapat diwujudkan.

---

## BAB II — TUJUAN

### 2.1 Tujuan Pengembangan

1. **Membangun AI Food Scanner Berbasis Multimodal Vision** — Mengembangkan fitur pemindai makanan menggunakan Google Gemini AI API yang mampu mengenali jenis makanan/minuman dari foto dan menghitung kandungan gula, kalori, karbohidrat, serta protein secara otomatis merujuk pada standar BPOM RI dan TKPI Kemenkes RI.

2. **Mengimplementasikan Algoritma Batas Gula Personal** — Menyusun mesin kalkulasi metabolik yang menghitung Berat Badan Ideal (BBI), Basal Metabolic Rate (BMR), dan Total Daily Energy Expenditure (TDEE) berdasarkan pedoman PERKENI 2024, WHO (5% dari TDEE), dan ADA, lengkap dengan koreksi faktor risiko merokok (*nicotine correction*).

3. **Mengintegrasikan Kalkulator Skrining FINDRISC** — Membangun modul skrining risiko diabetes 10 tahun ke depan berbasis 8 parameter *Finnish Diabetes Risk Score* yang tervalidasi untuk populasi Indonesia.

4. **Menyediakan Modul Edukasi Gizi Kontekstual** — Menyajikan basis data Indeks Glikemik (GI) 50+ bahan pangan Indonesia, 12 resep makanan rendah GI, artikel penangkal mitos diabetes, dan glosarium istilah medis.

5. **Membangun Habit Builder & Laporan Periodik** — Mengembangkan sistem pengingat kebiasaan sehat harian (minum air, olahraga, kontrol porsi) dan pemantauan statistik harian/mingguan untuk mendukung perubahan perilaku jangka panjang.

### 2.2 Manfaat Perangkat Lunak

| Pemangku Kepentingan | Manfaat |
|---|---|
| **Penyandang Diabetes & Individu Berisiko** | Pemantauan nutrisi harian secara real-time, peringatan visual makanan (aman/waspada/bahaya), peningkatan literasi gizi mandiri |
| **Tenaga & Fasilitas Kesehatan** | Catatan riwayat asupan gizi dan kepatuhan diet pasien yang terstruktur melalui laporan harian/mingguan |
| **Ilmu Pengetahuan & Kesehatan Digital** | Proof-of-concept integrasi AI generatif multimodal dalam domain gizi klinis |

### 2.3 Keterkaitan dengan SDGs 2030

- **SDG 3 (Kehidupan Sehat dan Sejahtera):** Penurunan angka komplikasi penyakit tidak menular melalui pengelolaan mandiri yang lebih baik.
- **SDG 9 (Industri, Inovasi, dan Infrastruktur):** Pemanfaatan inovasi teknologi digital untuk layanan kesehatan masyarakat.

---

## BAB III — NILAI INOVASI DAN DAMPAK PEMANFAATAN

### 3.1 Kebaruan (Novelty) GlukoLens

GlukoLens menawarkan kebaruan pada empat aspek utama yang membedakannya dari aplikasi pemantau nutrisi yang sudah ada:

| # | Aspek Inovasi | Keterangan |
|---|---|---|
| 1 | **AI Vision Scanner + Kalkulasi Klinis** | Integrasi pemindaian visual berbasis AI multimodal (Google Gemini) dengan algoritma klinis personal PERKENI 2024. Pengguna cukup memotret makanan untuk mendapat analisis gizi tervalidasi secara medis. |
| 2 | **Koreksi Nikotin (*Nicotine Correction*)** | Satu-satunya aplikasi yang menghitung variabel koreksi penurunan sensitivitas insulin akibat paparan nikotin (berbasis studi GLUT4). Perokok aktif mendapat batas gula yang diperketat 15% dibanding bukan perokok. |
| 3 | **Skrining FINDRISC Terintegrasi** | Modul kalkulator risiko diabetes 10 tahun menggunakan instrumen *Finnish Diabetes Risk Score* yang tervalidasi, memungkinkan skrining dini bagi masyarakat yang belum terdiagnosis. |
| 4 | **Penolakan Otomatis Objek Non-Makanan** | Sistem validasi cerdas (`is_food: false`) yang menolak memproses foto benda mati, dokumen, hewan, atau wajah manusia — mencegah masuknya data sampah ke rekam nutrisi pengguna. |

### 3.2 Analisis Komparatif

| Fitur | Aplikasi Konvensional (cth. KCal AI) | **GlukoLens** |
|---|---|---|
| **Fokus Aplikasi** | Manajemen kalori umum (fitness & diet) | Manajemen glukosa darah & prevensi klinis diabetes |
| **Metode Input Makanan** | Pencarian teks manual / foto generik | AI Vision Scanner (Google Gemini API) |
| **Batas Gula Harian** | Angka statis / standar generik | Formula personal BBI + BMR + TDEE (PERKENI, WHO, ADA) |
| **Koreksi Nikotin** | Tidak dihitung | ✅ Koreksi GLUT4 -15% bagi perokok aktif |
| **Skrining Prevensi** | Tidak tersedia | ✅ FINDRISC 10 Tahun |
| **Konteks Pangan** | Basis data Barat/Internasional | ✅ Integrasi TKPI Kemenkes RI + 12 Resep Low-GI Nusantara |
| **Handling Non-Makanan** | Error / Hasil deteksi palsu | ✅ Deteksi `is_food: false` dengan dialog edukatif |

### 3.3 Dampak yang Diharapkan

- **Jangka Pendek:** Meningkatkan kesadaran penderita diabetes dalam mengontrol asupan gula harian melalui antarmuka yang mudah digunakan.
- **Jangka Menengah:** Mendukung kepatuhan terapi nutrisi medis dan membantu tenaga kesehatan memantau progres diet pasien.
- **Jangka Panjang:** Berkontribusi pada penurunan angka komplikasi diabetes (retinopati, neuropati, nefropati) di Indonesia melalui pendekatan prevensi berbasis teknologi.

---

## BAB IV — DESKRIPSI FUNGSIONAL DAN FITUR PERANGKAT LUNAK

### 4.1 Arsitektur Sistem

GlukoLens dibangun menggunakan arsitektur berlapis (*layered architecture*) dengan komponen utama sebagai berikut:

```
┌─────────────────────────────────────────────┐
│           LAPISAN ANTARMUKA (UI)            │
│  Flutter 3 · Provider State Management      │
│  Material Design 3 · Google Fonts (DM Sans) │
└───────────────────┬─────────────────────────┘
                    │
┌───────────────────▼─────────────────────────┐
│          LAPISAN LOGIKA BISNIS              │
│  Medical Engine · FINDRISC Calculator       │
│  Gemini AI Service · Notification Service   │
└────────┬──────────────────────┬─────────────┘
         │                      │
┌────────▼────────┐  ┌──────────▼──────────────┐
│  Google Gemini  │  │  Supabase BaaS           │
│  Vision API     │  │  PostgreSQL + Auth + RLS  │
│  (AI Multimodal)│  │  (Cloud Data Storage)     │
└─────────────────┘  └──────────────────────────┘
```

**Alur Navigasi Utama:**

```
Pertama kali buka ─► AuthScreen (Login/Daftar)
                           │
                           ▼
                    Medical Profiling Wizard (7 Langkah)
                           │
                           ▼
                    Onboarding Screen (3 Slide)
                           │
                           ▼
               ┌───────────┴───────────┐
               │    MainNavigationHub  │
               │  (Bottom Navigation)  │
               └───────────┬───────────┘
                           │
        ┌──────────────────┼──────────────────────┐
        ▼                  ▼                       ▼
  [Beranda]          [Kamera AI]              [Edukasi]
  Dashboard      AI Food Scanner         Education Center
        ▼                  ▼                       ▼
  [Laporan]           [Profil]
  Reports &        User Profile &
  Analytics        Medical Settings
```

### 4.2 Modul-Modul Utama dan Penjelasan Fitur

#### **Modul 1: Otentikasi & Profil Pengguna**

**RF-01 — Core Authentication**

Sistem otentikasi pengguna menggunakan **Supabase Auth** yang menyediakan keamanan tingkat enterprise. Fitur yang tersedia:
- Pendaftaran akun baru melalui Email & Password.
- Masuk (*Sign In*) menggunakan kredensial email atau **Single Sign-On (SSO) Google OAuth**.
- Manajemen sesi persisten — pengguna tetap terautentikasi setelah menutup aplikasi.
- Reset kata sandi via tautan email.
- Keluar (*Sign Out*) yang membersihkan semua cache sesi lokal.

**RF-02 — Medical Profiling Wizard (7 Langkah)**

Saat pertama kali mendaftar, pengguna melalui wizard profil medis 7 langkah yang mengumpulkan parameter berikut:

| Langkah | Parameter |
|---|---|
| 1 | Nama lengkap, usia, jenis kelamin biologis |
| 2 | Tinggi badan (cm), Berat badan (kg) |
| 3 | Lingkar pinggang (cm) |
| 4 | Status diabetes (Non-Diabetes / Pre-Diabetes / Tipe 1 / Tipe 2 / Gestasional) |
| 5 | Riwayat konsumsi obat antihipertensi & hiperglikemia keluarga |
| 6 | Tingkat aktivitas fisik harian (Bed rest / Ringan / Sedang / Berat) |
| 7 | Status merokok & jumlah batang rokok per hari |

---

#### **Modul 2: Mesin Kalkulasi Medis (Medical & Risk Engine)**

**RF-03 — Personal Sugar Limit Calculator**

Sistem menghitung batas gula harian secara otomatis menggunakan 5 tahapan algoritma klinis:

**Tahap 1 — Berat Badan Ideal (BBI)** *(Rumus Broca Termodifikasi PERKENI 2024)*
```
BBI = (Tinggi Badan - 100) - [10% × (Tinggi Badan - 100)]
```
*Pengecualian: Pria TB < 160 cm & Wanita TB < 150 cm tanpa pemotongan 10%*

**Tahap 2 — Kebutuhan Kalori Basal (KKB / BMR)**
```
KKB Pria   = BBI × 30 kkal
KKB Wanita = BBI × 25 kkal
```

**Tahap 3 — Total Daily Energy Expenditure (TDEE)**
```
TDEE = KKB + Faktor Aktivitas - Faktor Usia
- Bed rest: +10% | Ringan: +20% | Sedang: +30% | Berat: +40-50%
- Usia 40-59: -5% | Usia 60-69: -10% | Usia >70: -20%
```

**Tahap 4 — Batas Gula Harian (WHO/ADA)**
```
Batas Gula = (5% × TDEE) ÷ 4 gram
```

**Tahap 5 — Koreksi Nikotin (Inovasi GlukoLens)**
```
Batas Final (Perokok)    = Batas Normal × 0,85
Batas Final (Non-Perokok) = Batas Normal
```

**RF-11 — FINDRISC Risk Assessment**

Kalkulator risiko diabetes 10 tahun menggunakan instrumen *Finnish Diabetes Risk Score* dengan 8 parameter:

| Parameter FINDRISC | Rentang Skor |
|---|---|
| Usia | 0–4 |
| Indeks Massa Tubuh (BMI) | 0–3 |
| Lingkar Pinggang | 0–4 |
| Aktivitas Fisik ≥30 menit/hari | 0–2 |
| Konsumsi Sayur/Buah Harian | 0–1 |
| Konsumsi Obat Antihipertensi | 0–2 |
| Riwayat Gula Darah Tinggi | 0–5 |
| Riwayat Diabetes Keluarga | 0–5 |
| **Total Maksimum** | **26 poin** |

**Interpretasi Hasil:**

| Skor | Kategori Risiko | Probabilitas Diabetes |
|---|---|---|
| 0–7 | 🟢 Rendah (*Low*) | < 1% |
| 8–11 | 🟡 Sedikit Tinggi (*Slightly Elevated*) | ~ 4% |
| 12–14 | 🟠 Sedang (*Moderate*) | ~ 17% |
| 15–20 | 🔴 Tinggi (*High*) | ~ 33% |
| ≥ 21 | 🔴 Sangat Tinggi (*Very High*) | ~ 50% |

---

#### **Modul 3: Pemindai Makanan AI (AI Food Scanner)**

**RF-04 — AI Image Capture**

Antarmuka kamera responsif memungkinkan pengguna:
- Mengambil foto makanan/minuman langsung dari **kamera perangkat** dalam mode portrait maupun landscape.
- Memilih gambar beresolusi tinggi dari **galeri perangkat**.
- Melihat pratinjau foto sebelum mengirim ke AI untuk analisis.
- Memilih **kategori waktu makan**: Sarapan, Makan Siang, Makan Malam, atau Camilan.

**RF-05 — AI Food & Nutrition Recognition**

Integrasi dengan **Google Gemini Vision API** melalui skema *Structured JSON Output Prompting*. Setiap analisis menghasilkan:

| Data Output | Keterangan |
|---|---|
| `food_name` | Nama makanan/minuman yang terdeteksi |
| `sugar_grams` | Kandungan gula dalam gram |
| `calories` | Total kalori (kkal) |
| `carbs_grams` | Kandungan karbohidrat dalam gram |
| `protein_grams` | Kandungan protein dalam gram |
| `warning_level` | 🟢 Safe / 🟡 Caution / 🔴 Danger |
| `mitigation_advice` | Saran mitigasi gizi dan aktivitas pembakar glukosa |
| `itemized_components` | Rincian komponen bahan penyusun menu |

**Sistem Peringatan Visual:**

| Level | Kondisi Gula | Warna Indikator |
|---|---|---|
| 🟢 **SAFE** | < 5 gram gula | Hijau |
| 🟡 **CAUTION** | 5–15 gram gula | Oranye/Kuning |
| 🔴 **DANGER** | > 15 gram gula | Merah |

**RF-06 — Multi-Model AI Fallback**

Arsitektur *fault-tolerant* bertingkat yang secara otomatis beralih ke model AI alternatif apabila endpoint utama gagal:

```
gemini-3.6-flash  →  gemini-3.5-flash  →  gemini-flash-latest
                   →  gemini-2.0-flash-lite  →  gemini-2.0-flash
```

**RF-07 — Non-Food Object Validation**

Mekanisme validasi cerdas mendeteksi apakah citra merupakan makanan/minuman yang valid (`is_food: true/false`). Apabila pengguna memotret benda mati, dokumen, wajah, atau hewan, sistem menampilkan **dialog galat edukatif** dengan instruksi pemotretan ulang — tanpa mencatat data ke database.

---

#### **Modul 4: Pelacak Nutrisi & Dashboard Visual**

**RF-08 — Meal Tracker**

Pencatatan log makan harian dengan:
- Penyimpanan ke **local state** dan **Supabase cloud** secara sinkron.
- Kategorisasi waktu makan (Sarapan / Makan Siang / Makan Malam / Camilan).
- Timeline visual meal log harian yang dapat di-*scroll*.
- Riwayat foto dan detail nutrisi setiap entri.

**RF-09 — Dashboard Dual Circular Progress Ring**

Tampilan visual utama (*Home Dashboard*) dengan **dua cincin progres melingkar konsentris**:

- **Cincin Luar (Gula):** Memvisualisasikan total gram gula terkonsumsi hari ini terhadap kuota batas maksimal gula harian. Warna berubah dinamis: Hijau → Oranye → Merah berdasarkan persentase pemakaian.
- **Cincin Dalam (Kalori):** Memvisualisasikan asupan kalori harian terhadap target TDEE pengguna.

Dashboard juga menampilkan:
- Ringkasan nutrisi harian (gula, kalori, karbohidrat, protein).
- Habit Tracker dengan status kebiasaan hari ini.
- Timeline meal log terkini.

**RF-10 — Analytics & Weekly Reports**

Laporan analitik yang dihasilkan meliputi:
- Grafik tren konsumsi **gula vs kalori per hari** (7 hari terakhir).
- **Rasio distribusi status makanan**: Safe vs Caution vs Danger (pie chart / bar chart).
- Laporan mingguan komparatif (minggu ini vs minggu lalu).
- Ringkasan statistik: rata-rata gula harian, total kalori, hari terbanyak melebihi kuota.

---

#### **Modul 5: Intervensi Perilaku & Edukasi**

**RF-12 — Habit Tracker & Streak Counter**

Pelacak kepatuhan 4 kebiasaan harian pencegahan komplikasi diabetes:

| Kebiasaan | Target |
|---|---|
| 💧 Minum Air Putih | 2 Liter / hari |
| 🚶 Aktivitas Fisik / Jalan Kaki | 30 menit / hari |
| 🥗 Porsi Makan Rendah Gula | Setiap hari |
| 🩸 Cek Kadar Gula Darah | Sesuai anjuran dokter |

Fitur *Streak Counter* mengakumulasi hari berturut-turut untuk meningkatkan motivasi pengguna.

**RF-13 — Smoking Cessation Tracker (Tapering Rokok)**

Fitur khusus perokok penderita diabetes:
- Pencatatan target penurunan jumlah batang rokok harian secara bertahap (*gradual cessation plan*).
- Kalkulasi jumlah rokok yang berhasil dihindari.
- Tampilan dampak pemulihan sensitivitas insulin seiring berkurangnya konsumsi rokok.
- Proyeksi perbaikan batas gula harian seiring progres berhenti merokok.

**RF-14 — Edukasi Diabetes Terintegrasi**

Pusat literasi kesehatan digital yang menyajikan 4 sub-modul:

1. **Database Indeks Glikemik (GI):** Daftar 50+ makanan lokal Indonesia beserta nilai GI (Rendah/Sedang/Tinggi) dan beban glikemik (*Glycemic Load*).
2. **Resep Sehat Low-GI:** 12 resep masakan lezat ramah diabetes lengkap dengan petunjuk memasak dan takaran kalori.
3. **Artikel Edukasi Medis:** Artikel terpercaya mengenai penanganan diabetes, nutrisi, dan gaya hidup sehat.
4. **Glosarium Medis:** Kamus istilah medis (HbA1c, Resistensi Insulin, Hipoglikemia, Neuropati, BMR, TDEE, dll).

**RF-15 — Smart Local Notification**

Sistem pengingat otomatis berbasis *local notification*:

| Pengingat | Jadwal Default |
|---|---|
| Sarapan | 07:00 |
| Makan Siang | 12:30 |
| Makan Malam | 19:00 |
| Minum Air Berkala | Setiap 2 jam |
| Pengingat Cek Gula Darah | Dapat dikustomisasi |
| Jadwal Obat / Insulin | Dapat dikustomisasi |

---

## BAB V — PANDUAN INSTALASI DAN PENGGUNAAN

### 5.1 Persyaratan Sistem

| Komponen | Spesifikasi Minimum |
|---|---|
| **Sistem Operasi** | Android 5.0 (Lollipop / API Level 21) ke atas |
| **RAM** | 2 GB (disarankan 3 GB ke atas) |
| **Penyimpanan Internal** | 150 MB ruang kosong |
| **Kamera** | Kamera belakang (untuk AI Food Scanner) |
| **Koneksi Internet** | Diperlukan untuk AI Scanner & sinkronisasi cloud |
| **Versi Flutter Runtime** | Otomatis terbundel dalam APK |

### 5.2 Panduan Instalasi APK

1. **Unduh File APK**
   - Dapatkan file `GlukoLens_v1.0.0.apk` dari sumber distribusi resmi tim (tautan akan diberikan terpisah).

2. **Aktifkan Instalasi dari Sumber Tidak Dikenal**
   - Buka **Pengaturan** → **Biometrik dan Keamanan** → **Instal aplikasi tidak dikenal**.
   - Aktifkan izin untuk browser/file manager yang digunakan mengunduh APK.

3. **Instal APK**
   - Buka file `GlukoLens_v1.0.0.apk` dari notifikasi unduhan atau File Manager.
   - Ketuk **"Instal"** pada dialog konfirmasi Android.
   - Tunggu proses instalasi selesai (±10–30 detik).

4. **Buka Aplikasi**
   - Ketuk **"Buka"** atau cari ikon GlukoLens di layar utama/laci aplikasi.

### 5.3 Panduan Penggunaan Pertama Kali

#### Langkah 1: Daftar Akun

1. Buka aplikasi GlukoLens.
2. Pada layar **AuthScreen**, ketuk **"Daftar Sekarang"**.
3. Masukkan alamat surel aktif dan kata sandi (minimal 8 karakter).
4. Ketuk **"Buat Akun"**.
   - *Alternatif: Ketuk "Masuk dengan Google" untuk menggunakan akun Google Anda secara langsung.*

#### Langkah 2: Lengkapi Profil Medis (Wajib — Tidak Dapat Dilewati)

1. Wizard 7 Langkah akan muncul secara otomatis setelah pendaftaran.
2. Isi setiap langkah secara jujur dan akurat (data ini menentukan kalkuasi batas gula Anda).
3. Pada langkah terakhir, sistem akan menghitung dan menampilkan **batas gula harian personal** Anda.
4. Ketuk **"Selesai & Mulai"**.

#### Langkah 3: Pahami Onboarding

1. Layar onboarding 3 slide menjelaskan fitur utama GlukoLens.
2. Geser ke kanan atau ketuk **"Selanjutnya"** untuk melanjutkan.
3. Ketuk **"Mulai Perjalanan Sehat"** untuk masuk ke dashboard utama.

#### Langkah 4: Gunakan AI Food Scanner

1. Dari **navbar bawah**, ketuk tombol **kamera bundar** di tengah (Tab 2).
2. Pilih kategori waktu makan (Sarapan / Siang / Malam / Camilan).
3. Ketuk **"Ambil Foto"** untuk membuka kamera, atau **"Pilih dari Galeri"**.
4. Arahkan kamera ke makanan/minuman Anda dan ambil foto.
5. Ketuk **"Analisis dengan AI"**.
6. Tunggu hasil analisis (biasanya 3–8 detik).
7. Review halaman **Hasil Analisis** yang menampilkan:
   - Kandungan gula, kalori, karbohidrat, protein.
   - Level peringatan (Safe / Caution / Danger).
   - Saran mitigasi gizi.
   - Rincian komponen makanan.
8. Ketuk **"Tambah ke Log Makanan"** untuk menyimpan ke riwayat harian.

#### Langkah 5: Pantau Dashboard Harian

1. Buka tab **"Beranda"** (ikon rumah di navbar kiri bawah).
2. Amati **Dual Circular Progress Ring**:
   - Cincin luar = sisa kuota gula harian Anda.
   - Cincin dalam = asupan kalori vs target TDEE.
3. Tandai kebiasaan harian yang telah dilakukan di **Habit Tracker**.

#### Langkah 6: Lihat Laporan Mingguan

1. Buka tab **"Laporan"** (ikon grafik).
2. Pilih periode: Mingguan atau Bulanan.
3. Analisis tren konsumsi gula dan kalori Anda.

#### Langkah 7: Eksplorasi Modul Edukasi

1. Buka tab **"Edukasi"** (ikon buku).
2. Jelajahi Database GI, Resep Sehat, Artikel, atau Glosarium.

---

## BAB VI — SCREENSHOT PERANGKAT LUNAK

*(Screenshot menampilkan tampilan nyata aplikasi GlukoLens versi 1.0.0 pada perangkat Android)*

> **Catatan:** Screenshot terlampir pada Lampiran A dokumen ini.

### 6.1 Daftar Screenshot

| No. | Nama Layar | Deskripsi |
|---|---|---|
| SS-01 | Layar Autentikasi | Halaman Login/Daftar dengan pilihan Google SSO |
| SS-02 | Medical Profiling Wizard | Formulir profil medis 7 langkah |
| SS-03 | Dashboard Utama | Dual Circular Progress Ring + Habit Tracker |
| SS-04 | AI Food Scanner | Antarmuka kamera + pilih kategori makan |
| SS-05 | Hasil Analisis AI | Detail nutrisi + warning level + saran mitigasi |
| SS-06 | Laporan Mingguan | Grafik tren gula & kalori + distribusi status |
| SS-07 | Modul Edukasi | Database GI + Resep Sehat + Artikel |
| SS-08 | Profil & FINDRISC | Halaman profil + kalkulator risiko diabetes |
| SS-09 | Pengaturan Notifikasi | Kustomisasi jadwal pengingat |
| SS-10 | Dialog Non-Makanan | Tampilan error validasi objek bukan makanan |

---

## LAMPIRAN A — SCREENSHOT APLIKASI

*[Halaman ini menyertakan screenshot aplikasi GlukoLens — gambar terlampir dalam folder `/docs/pendukung/screenshots/`]*

---

## LAMPIRAN B — SKEMA DATABASE

Database GlukoLens menggunakan PostgreSQL via Supabase dengan tabel-tabel utama:

| Tabel | Fungsi |
|---|---|
| `user_profiles` | Data antropometri, parameter medis, dan batas gula personal |
| `meal_entries` | Riwayat log makanan beserta hasil analisis nutrisi AI |
| `habit_entries` | Log kebiasaan harian dan streak counter |
| `notification_settings` | Preferensi jadwal notifikasi pengguna |

Seluruh tabel dilindungi dengan **Row Level Security (RLS)** — setiap pengguna hanya dapat mengakses data miliknya sendiri.

---

## LAMPIRAN C — DAFTAR PUSTAKA

1. International Diabetes Federation, "IDF Diabetes Atlas Edisi ke-11," IDF, Brussels, 2024.
2. Kementerian Kesehatan RI, "Survei Kesehatan Indonesia (SKI) 2023," BKPK Kemenkes RI, Jakarta, 2023.
3. PERKENI, "Pedoman Pengelolaan dan Pencegahan Diabetes Melitus Tipe 2 Dewasa di Indonesia 2024," PB PERKENI, Jakarta, 2024.
4. BPOM RI, "Peraturan BPOM Nomor 22 Tahun 2021 tentang Pedoman Label Pangan Olahan," BPOM RI, Jakarta, 2021.
5. Kemenkes RI, "Pedoman Batas Konsumsi Gula, Garam, dan Lemak (GGL)," Kemenkes RI, Jakarta, 2022.
6. ADA Professional Practice Committee, "Standards of Care in Diabetes — 2025," Diabetes Care, vol. 48, suppl. 1, S1–S352, Jan. 2025.
7. R. S. Hidayat et al., "Validasi dan Penerapan FINDRISC pada Masyarakat Indonesia," Jurnal Penyakit Dalam Indonesia, vol. 10, no. 2, hal. 89–96, Jun. 2023.
8. M. A. Pratama et al., "Pengaruh Paparan Nikotin terhadap Resistensi Insulin," JKKI, vol. 13, no. 1, hal. 45–52, Apr. 2022.
9. Google, "Gemini API Documentation," Google AI for Developers, 2025.
10. Supabase, "Supabase Documentation — PostgreSQL & Auth," Supabase Cloud, 2025.
