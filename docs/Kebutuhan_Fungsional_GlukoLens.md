# Spesifikasi Kebutuhan Fungsional (Software Requirements Specification)
## Aplikasi GlukoLens — Platform Manajemen Diabetes & Pemantau Nutrisi Cerdas Berbasis AI

**Dokumen:** Spesifikasi Kebutuhan Fungsional (Functional Requirements)  
**Proyek:** GlukoLens (GEMASTIK 2026)  
**Versi:** 1.0.0  
**Tanggal:** 16 Agustus 2026  
**Status Pengembangan:** Selesai (100% Implemented & Verified)

---

## 1. Pendahuluan

Dokumen ini mendefinisikan seluruh **Kebutuhan Fungsional (Functional Requirements / RF)** dari aplikasi mobile **GlukoLens**. GlukoLens adalah aplikasi kesehatan berbasis kecerdasan buatan (*multimodal AI vision*) yang dirancang khusus untuk memonitor asupan gula, kalori, dan nutrisi harian penderita diabetes melitus dan individu berisiko tinggi (*pre-diabetes*), dilengkapi dengan kalkulasi klinis personal (PERKENI, Kemenkes RI, WHO, dan FINDRISC) serta modul perubahan perilaku (*behavioral intervention*).

---

## 2. Tabel Kebutuhan Fungsional (Functional Requirements Matrix)

Berikut adalah matriks kebutuhan fungsional aplikasi GlukoLens:

| Kode | Kebutuhan Fungsional | Target modul | Progress | Status |
| :---: | :--- | :--- | :---: | :---: |
| **RF-01** | Sistem dapat melakukan registrasi dan otentikasi pengguna melalui surel dan kata sandi (Supabase Auth), serta mendukung pilihan *sign in* menggunakan akun Google. | Core Auth | 100% | Selesai |
| **RF-02** | Sistem dapat menyimpan dan memperbarui profil medis pengguna (data antropometri, riwayat penyakit, status merokok, dsb.). | User Profile | 100% | Selesai |
| **RF-03** | Sistem dapat menghitung BBI, BMR, TDEE, dan batas gula harian secara otomatis berdasarkan data profil pengguna. | Medical Engine | 100% | Selesai |
| **RF-04** | Sistem dapat mengambil atau memilih foto makanan/minuman melalui kamera atau galeri perangkat. | AI Scanner | 100% | Selesai |
| **RF-05** | Sistem dapat mengirim citra ke Gemini API dan menerima hasil identifikasi jenis pangan beserta estimasi gizi. | AI Scanner | 100% | Selesai |
| **RF-06** | Sistem dapat beralih ke model kecerdasan buatan cadangan apabila permintaan ke model utama gagal (*fallback*). | AI Fallback | 100% | Selesai |
| **RF-07** | Sistem dapat mendeteksi dan menampilkan dialog galat interaktif apabila objek pada citra bukan makanan/minuman. | AI Error Handler | 100% | Selesai |
| **RF-08** | Sistem dapat mencatat entri makan (*meal_entries*) beserta kategori waktu makan dan tingkat peringatan (*safe/caution/danger*). | Meal Tracker | 100% | Selesai |
| **RF-09** | Sistem dapat menampilkan *dashboard* visual berupa *Dual Circular Progress Ring* untuk pemakaian gula dan kalori harian. | UI / Dashboard | 100% | Selesai |
| **RF-10** | Sistem dapat menghasilkan laporan dan analitik mingguan berdasarkan riwayat entri makan pengguna. | Analytics Engine | 100% | Selesai |
| **RF-11** | Sistem dapat menghitung skor risiko diabetes tipe 2 sepuluh tahun ke depan menggunakan instrumen FINDRISC. | FINDRISC Engine | 100% | Selesai |
| **RF-12** | Sistem dapat mencatat dan melacak progres kebiasaan sehat harian (*habit tracker*) beserta hitungan *streak*. | Behavioral Module | 100% | Selesai |
| **RF-13** | Sistem dapat mencatat dan melacak target pengurangan jumlah batang rokok harian secara bertahap. | Behavioral Module | 100% | Selesai |
| **RF-14** | Sistem dapat menampilkan basis data indeks glikemik, resep sehat rendah indeks glikemik, artikel edukasi, dan glosarium istilah medis. | Edukasi | 100% | Selesai |
| **RF-15** | Sistem dapat mengatur jadwal dan memicu notifikasi pengingat lokal untuk waktu makan, minum obat, dan kebiasaan sehat. | Smart Notification | 100% | Selesai |

---

## 3. Rincian Spesifikasi Kebutuhan Fungsional

### 3.1. Modul Otentikasi & Pengguna (Core Auth & User Profile)

#### **RF-01: Core Auth**
* **Deskripsi:** Mengatur otentikasi identitas pengguna untuk menjamin privasi dan keamanan data rekam medis.
* **Fitur Utama:**
  * Pendaftaran akun baru via Email & Password.
  * Masuk (*Sign In*) menggunakan kredensial email atau integrasi *Single Sign-On* (Google OAuth).
  * Manajemen sesi persisten via Supabase Auth client.
  * Fitur reset kata sandi dan keluar (*Sign Out*).
* **Komponen Terkait:** `lib/screens/auth_screen.dart`, `lib/services/supabase_service.dart`.

#### **RF-02: User Profile**
* **Deskripsi:** Pengumpulan data parameter antropometri dan rekam kesehatan dasar pengguna saat awal pendaftaran (*medical profiling wizard*) maupun pembaruan berkala.
* **Parameter Data:**
  * Nama lengkap, usia, jenis kelamin biologis.
  * Tinggi badan (cm), Berat badan (kg), Lingkar pinggang (cm).
  * Status diabetes (Non-Diabetes, Pre-Diabetes, Tipe 1, Tipe 2, Gestasional).
  * Riwayat konsumsi obat antihipertensi, riwayat hiperglikemia keluarga.
  * Tingkat aktivitas fisik harian (Bed rest, Ringan, Sedang, Berat).
  * Status merokok (Bukan perokok / Perokok aktif) beserta konsumsi batang rokok per hari.
* **Komponen Terkait:** `lib/screens/medical_profiling_screen.dart`, `lib/screens/profile_screen.dart`, `lib/models/user_profile.dart`.

---

### 3.2. Modul Mesin Kalkulasi Medis (Medical & Risk Engine)

#### **RF-03: Medical Engine**
* **Deskripsi:** Menjalankan algoritma klinis personalisasi batas asupan nutrisi secara otomatis saat profil pengguna disimpan atau diperbarui.
* **Formula Klinis:**
  1. **BBI (Berat Badan Ideal):** Rumus Broca termodifikasi PERKENI 2024:
     $$\text{BBI} = (\text{TB} - 100) - 10\% \times (\text{TB} - 100)$$
     *(Pria < 160 cm & Wanita < 150 cm tanpa pemotongan 10%)*
  2. **BMR / KKB (Kebutuhan Kalori Basal):**
     * Pria: $\text{BBI} \times 30\text{ kkal}$
     * Wanita: $\text{BBI} \times 25\text{ kkal}$
  3. **TDEE (Total Daily Energy Expenditure):**
     $$\text{TDEE} = \text{KKB} + \text{Faktor Aktivitas (10--50\%)} - \text{Faktor Usia (0--20\%) } \pm \text{Koreksi BB}$$
  4. **Batas Gula Harian:**
     * Standar Sehat: Maksimal $5\% - 10\%$ TDEE ($1\text{ gram gula} = 4\text{ kkal}$).
     * Pasien Diabetes / Pre-diabetes: Batas ketat $\le 25\text{ gram/hari}$ (Kemenkes RI/WHO).
     * **Koreksi Nikotin GlukoLens:** Pengetatan tambahan $10\% - 20\%$ untuk perokok aktif akibat penurunan resistensi insulin vaskular.
* **Komponen Terkait:** `lib/models/user_profile.dart`, `docs/Perhitungan_Batas_Gula_GlukoLens.md`.

#### **RF-11: FINDRISC Engine**
* **Deskripsi:** Melakukan penilaian stratifikasi risiko komprehensif atas kemungkinan terjangkit Diabetes Melitus Tipe 2 dalam rentang waktu 10 tahun ke depan menggunakan standar *Finnish Diabetes Risk Score*.
* **Parameter Evaluasi:** Usia, BMI, Lingkar Pinggang, Aktivitas Fisik $\ge 30$ menit, Konsumsi Sayur/Buah harian, Konsumsi Obat Hipertensi, Riwayat Gula Darah Tinggi, dan Riwayat Diabetes Keluarga.
* **Output:** Total skor (0–26) beserta kategori risiko (*Low, Slightly Elevated, Moderate, High, Very High*) dan saran intervensi klinis.
* **Komponen Terkait:** `lib/services/findrisc_calculator.dart`.

---

### 3.3. Modul Pemindai Makanan Berbasis AI (AI Scanner & Fail-Safe)

#### **RF-04: AI Image Capture**
* **Deskripsi:** Antarmuka pemindaian responsif yang memungkinkan pengguna mengambil foto makanan/minuman secara instan dari kamera atau memilih gambar beresolusi tinggi dari galeri perangkat.
* **Komponen Terkait:** `lib/screens/ai_scanner_screen.dart`.

#### **RF-05: AI Food & Nutrition Recognition**
* **Deskripsi:** Integrasi dengan Google Gemini Vision API melalui skema *Structured JSON Output Prompting* untuk membedah komposisi makanan Indonesia dan produk kemasan berlabel BPOM.
* **Output Analisis:**
  * Nama makanan dan takaran saji (*serving size*).
  * Gramasi Gula (*sugar_grams*), Kalori (*calories*), Karbohidrat (*carbs_grams*), dan Protein (*protein_grams*).
  * Rincian komponen (*itemized components*) penyusun menu.
  * Level Peringatan (*Warning Level*): `safe` (<5g gula), `caution` (5–15g gula), `danger` (>15g gula).
  * Saran mitigasi gizi dan aktivitas pembakar glukosa.
* **Komponen Terkait:** `lib/services/gemini_service.dart`, `lib/screens/analysis_result_screen.dart`.

#### **RF-06: AI Multi-Model Fallback**
* **Deskripsi:** Arsitektur *fault-tolerant* bertingkat (*cascade model switching*) yang secara otomatis beralih ke model AI alternatif bila endpoint utama terkena limit kuota, latensi tinggi, atau kegagalan jaringan:
  $$\text{gemini-3.6-flash} \longrightarrow \text{gemini-3.5-flash} \longrightarrow \text{gemini-flash-latest} \longrightarrow \text{gemini-2.0-flash-lite} \longrightarrow \text{gemini-2.0-flash}$$
* **Komponen Terkait:** `lib/services/gemini_service.dart`.

#### **RF-07: AI Error & Non-Food Handler**
* **Deskripsi:** Mekanisme validasi cerdas untuk mendeteksi apakah citra yang diunggah merupakan makanan/minuman yang dapat dikonsumsi (`is_food: false`). Jika pengguna memotret benda mati, dokumen, wajah, atau hewan, sistem menampilkan dialog galat edukatif dan instruksi pemotretan ulang tanpa mencatat data sampah ke database.
* **Komponen Terkait:** `lib/services/gemini_service.dart`, `lib/screens/ai_scanner_screen.dart`.

---

### 3.4. Modul Pelacak Nutrisi & Visualisasi (Meal Tracker & UI Dashboard)

#### **RF-08: Meal Tracker**
* **Deskripsi:** Pencatatan log makan ke dalam riwayat harian berdasarkan slot waktu makan (*Breakfast*, *Lunch*, *Dinner*, *Snack*).
* **Fungsi:** Menyimpan data nutrisi, gambar sajian, waktu log, serta rincian bahan makanan ke dalam *local state* dan *Supabase database*.
* **Komponen Terkait:** `lib/models/meal_entry.dart`, `lib/providers/app_state.dart`.

#### **RF-09: Dashboard Dual Circular Progress Ring**
* **Deskripsi:** Tampilan visual utama (*Home Dashboard*) dengan indikator cincin ganda melingkar:
  * **Cincin Luar (Gula):** Memvisualisasikan total gram gula terkonsumsi hari ini terhadap kuota batas maksimal gula harian (dilengkapi perubahan warna dinamis: Hijau, Oranye, Merah).
  * **Cincin Dalam (Kalori):** Memvisualisasikan asupan kalori harian terhadap target TDEE pengguna.
* **Komponen Terkait:** `lib/screens/dashboard_screen.dart`, `lib/widgets/circular_progress_rings.dart`.

#### **RF-10: Analytics & Weekly Reports**
* **Deskripsi:** Menghasilkan laporan analitik komparatif mingguan dan bulanan, grafik tren konsumsi gula vs kalori per hari, dan rasio distribusi status makanan (*Safe vs Caution vs Danger*).
* **Komponen Terkait:** `lib/screens/reports_screen.dart`.

---

### 3.5. Modul Intervensi Perilaku & Edukasi (Behavioral, Habit & Education)

#### **RF-12: Habit Tracker & Streak Counter**
* **Deskripsi:** Pelacak kepatuhan kebiasaan harian untuk pencegahan komplikasi diabetes:
  * Target minum air putih 2 Liter/hari.
  * Target aktivitas fisik/jalan kaki 30 menit.
  * Kepatuhan porsi makan rendah gula.
  * Pengecekan kadar gula darah mandiri.
  * *Streak Counter:* Akumulasi hari berturut-turut untuk meningkatkan motivasi pengguna.
* **Komponen Terkait:** `lib/models/habit.dart`, `lib/providers/app_state.dart`, `lib/screens/dashboard_screen.dart`.

#### **RF-13: Smoking Cessation Tracker (Modul Tapering Rokok)**
* **Deskripsi:** Fitur khusus perokok penderita diabetes untuk mencatat target penurunan jumlah batang rokok harian bertahap (*gradual cessation plan*), menghitung jumlah rokok yang berhasil dihindari, serta menampilkan dampak pemulihan sensitivitas insulin.
* **Komponen Terkait:** `lib/models/user_profile.dart`, `lib/screens/profile_screen.dart`, `lib/providers/app_state.dart`.

#### **RF-14: Edukasi Diabetes Terintegrasi**
* **Deskripsi:** Pusat literasi kesehatan digital yang menyajikan:
  * **Database Indeks Glikemik (GI):** Daftar makanan lokal Indonesia beserta nilai GI (Rendah, Sedang, Tinggi) dan beban glikemik (*Glycemic Load*).
  * **Resep Sehat:** Resep masakan lezat ramah diabetes lengkap dengan petunjuk memasak dan takaran kalori.
  * **Artikel Edukasi:** Artikel medis terpercaya mengenai penanganan diabetes, nutrisi, dan gaya hidup sehat.
  * **Glosarium Medis:** Kamus istilah medis (misal: HbA1c, Resistensi Insulin, Hipoglikemia, Neuropati, BMR).
* **Komponen Terkait:** `lib/screens/education_screen.dart`, `lib/models/education_models.dart`, `lib/data/education_data.dart`.

#### **RF-15: Smart Local Notification**
* **Deskripsi:** Sistem pengingat waktu makan (Sarapan 07:00, Makan Siang 12:30, Makan Malam 19:00), pengingat minum air berkala, serta jadwal konsumsi obat/insulin yang dapat dikustomisasi mandiri oleh pengguna.
* **Komponen Terkait:** `lib/services/notification_service.dart`, `lib/screens/notification_settings_screen.dart`, `lib/models/notification_settings.dart`.

---

## 4. Matriks Ketertelusuran (Traceability Matrix: Modul vs File Implementasi)

| Modul Target | Kode RF | File Implementasi Utama |
| :--- | :---: | :--- |
| **Core Auth** | RF-01 | `lib/screens/auth_screen.dart`<br>`lib/services/supabase_service.dart` |
| **User Profile** | RF-02 | `lib/screens/medical_profiling_screen.dart`<br>`lib/screens/profile_screen.dart`<br>`lib/models/user_profile.dart` |
| **Medical Engine** | RF-03 | `lib/models/user_profile.dart`<br>`docs/Perhitungan_Batas_Gula_GlukoLens.md` |
| **AI Scanner** | RF-04, RF-05 | `lib/screens/ai_scanner_screen.dart`<br>`lib/screens/analysis_result_screen.dart`<br>`lib/services/gemini_service.dart` |
| **AI Fallback & Handler**| RF-06, RF-07 | `lib/services/gemini_service.dart`<br>`lib/screens/ai_scanner_screen.dart` |
| **Meal Tracker** | RF-08 | `lib/models/meal_entry.dart`<br>`lib/providers/app_state.dart` |
| **UI / Dashboard** | RF-09 | `lib/screens/dashboard_screen.dart` |
| **Analytics Engine** | RF-10 | `lib/screens/reports_screen.dart` |
| **FINDRISC Engine** | RF-11 | `lib/services/findrisc_calculator.dart`<br>`lib/screens/medical_profiling_screen.dart` |
| **Behavioral Module** | RF-12, RF-13 | `lib/models/habit.dart`<br>`lib/screens/profile_screen.dart`<br>`lib/providers/app_state.dart` |
| **Edukasi** | RF-14 | `lib/screens/education_screen.dart`<br>`lib/models/education_models.dart` |
| **Smart Notification** | RF-15 | `lib/services/notification_service.dart`<br>`lib/screens/notification_settings_screen.dart` |

---

## 5. Kesimpulan

Seluruh 15 kebutuhan fungsional di atas telah diimplementasikan secara penuh (**100% Progress / Status: Selesai**) pada arsitektur aplikasi Flutter GlukoLens. Integrasi antara mesin kalkulasi medis personal, pemrosesan citra makanan AI multimodal, modul pelacak nutrisi harian, dan sistem edukasi membentuk kesatuan platform digital yang solutif, ilmiah, dan siap dikompetisikan pada ajang GEMASTIK 2026.
