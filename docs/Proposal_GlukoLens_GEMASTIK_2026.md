# PROPOSAL PENGEMBANGAN PERANGKAT LUNAK

# GlukoLens — Aplikasi Pemantau Nutrisi Berbasis Kecerdasan Buatan untuk Manajemen Gula Darah Penderita Diabetes

**Kategori:** Pengembangan Perangkat Lunak — GEMASTIK 2026  
**Tim Pengembang:** TIM SAHATE (Hasan Al-Fatih, R Firaz Fawwaz Kartanagara)

---

## BAB I — LATAR BELAKANG IDE PERANGKAT LUNAK

### 1.1 Urgensi Permasalahan Diabetes di Indonesia
Diabetes melitus (DM) merupakan salah satu krisis kesehatan masyarakat terbesar yang dihadapi Indonesia pada abad ke-21. Berdasarkan data International Diabetes Federation (IDF) Atlas Edisi ke-11 (2024), Indonesia menempati peringkat ke-5 dunia dengan jumlah penyandang diabetes dewasa (usia 20–79 tahun) mencapai 20,4 juta jiwa [1]. Laporan Survei Kesehatan Indonesia (SKI) 2023 yang dirilis oleh Kementerian Kesehatan Republik Indonesia menunjukkan bahwa prevalensi diabetes melitus pada penduduk usia >=15 tahun mencapai 11,7%, di mana lebih dari 65% kasus belum terdiagnosis secara dini akibat minimnya kesadaran skrining mandiri di tingkat masyarakat [2].

Konsensus Perkumpulan Endokrinologi Indonesia (PERKENI 2024) dalam Pedoman Pengelolaan dan Pencegahan Diabetes Melitus Tipe 2 Dewasa di Indonesia menegaskan bahwa Terapi Nutrisi Medis (medical nutrition therapy) merupakan pilar utama penatalaksanaan diabetes [3]. Pasien diabetes diwajibkan untuk mengontrol asupan karbohidrat, kalori, dan khususnya gula secara presisi setiap harinya guna mencegah komplikasi akut maupun kronis seperti retinopati, neuropati, nefropati, dan penyakit kardiovaskular. Namun, kenyataan di lapangan menunjukkan bahwa sebagian besar penyandang diabetes di Indonesia mengalami kesulitan dalam menghitung kandungan nutrisi harian karena terbatasnya akses terhadap konsultasi ahli gizi profesional secara berkelanjutan.

### 1.2 Kesenjangan antara Kebutuhan dan Praktik di Lapangan
Metode konvensional pemantauan nutrisi harian masih bergantung pada pencatatan manual menggunakan buku harian makanan (food diary). Metode ini tidak praktis, rentan kesalahan manusia, dan membutuhkan pengetahuan teknis mengenai komposisi gizi bahan pangan yang jarang dimiliki masyarakat awam. Meskipun Peraturan BPOM Nomor 22 Tahun 2021 tentang Pedoman Label Pangan Olahan telah mewajibkan pencantuman Informasi Nilai Gizi (ING) pada produk kemasan [4], sebagian besar makanan yang dikonsumsi masyarakat Indonesia berupa masakan siap saji, hidangan olahan rumahan, maupun kuliner tradisional yang tidak memiliki label nutrisi resmi.

Di samping itu, rekomendasi ambang batas konsumsi Gula, Garam, dan Lemak (GGL) dari Kementerian Kesehatan RI [5] maupun batas maksimal gula 5% dari total kebutuhan energi harian menurut World Health Organization (WHO) dan American Diabetes Association (ADA) [6] bersifat generik. Rekomendasi tersebut belum memperhitungkan variasi profil metabolik individu seperti usia, berat badan ideal, Tingkat Aktivitas Fisik (TDEE), status merokok, dan kondisi klinis spesifik. Akibatnya, pasien diabetes kesulitan menerjemahkan batasan teoritis medis tersebut menjadi ukuran porsi makanan yang konkret dan aman dalam kehidupan sehari-hari.

### 1.3 Potensi Solusi Kecerdasan Buatan dan Backend-as-a-Service (BaaS)
Perkembangan pesat teknologi kecerdasan buatan multimodal, khususnya vision-language model seperti Google Gemini API, membuka peluang baru dalam pengenalan citra pangan (food image recognition). Model AI ini mampu mengidentifikasi jenis makanan, memperkirakan proporsi bahan, dan menghitung kandungan gula serta kalori secara instan hanya dari satu foto kamera smartphone [9]. Apabila kemampuan pemindaian visual ini dipadukan dengan rujukan resmi Tabel Komposisi Pangan Indonesia (TKPI) Kemenkes RI dan basis data USDA, estimasi gizi yang dihasilkan menjadi sangat adaptif dan relevan dengan pola konsumsi masyarakat Indonesia.

Didukung oleh infrastruktur Backend-as-a-Service (BaaS) modern seperti Supabase yang menyediakan basis data PostgreSQL terenkripsi dan autentikasi aman berbasis Row Level Security (RLS) [10], pengembangan aplikasi pemantau nutrisi cerdas yang responsif, terintegrasi, dan terjangkau kini dapat diwujudkan tanpa memerlukan biaya infrastruktur server yang membebani pengguna.

### 1.4 Kebaruan Solusi, Faktor Risiko Merokok, dan Skrining FINDRISC
Selain pola makan, terdapat faktor risiko klinis penting yang sering terabaikan dalam aplikasi pemantau gizi konvensional, yaitu kebiasaan merokok. Kajian ilmiah membuktikan bahwa paparan nikotin secara langsung memicu resistensi insulin melalui gangguan sensitivitas reseptor GLUT4 pada sel otot dan jaringan adiposa [8]. Oleh karena itu, individu perokok aktif memerlukan penyesuaian toleransi gula harian yang lebih ketat dibandingkan bukan perokok.

GlukoLens hadir sebagai solusi holistik yang mengintegrasikan pemindaian makanan berbasis AI visual dengan kalkulasi metabolik personal tervalidasi. GlukoLens juga mengintegrasikan instrumen skrining Finnish Diabetes Risk Score (FINDRISC) yang telah divalidasi untuk populasi Indonesia [7], memungkinkan masyarakat yang belum terdiagnosis untuk memprediksi risiko diabetes tipe 2 dalam 10 tahun ke depan secara mandiri.

### 1.5 Analisis Komparatif Aplikasi Eksisting
Saat ini telah beredar beberapa aplikasi pemantau gizi di pasaran, seperti KCal AI dan FatSecret. Namun, aplikasi tersebut umumnya dirancang untuk populasi umum (fitness & weight loss) dan memiliki keterbatasan signifikan dalam konteks manajemen klinis diabetes di Indonesia:

| Fitur / Parameter | Aplikasi Konvensional (cth. KCal AI) | GlukoLens (Solusi Usulan) |
|---|---|---|
| **Fokus Aplikasi** | Manajemen kalori umum (fitness & diet) | Manajemen glukosa darah & prevensi klinis diabetes |
| **Metode Input Makanan** | Pencarian teks manual / foto generik | AI Vision Scanner berbasis Google Gemini API [9] |
| **Batas Gula Harian** | Angka statis / standar generik | Formula personal BBI, BMR, TDEE (PERKENI [3], WHO [5], ADA [6]) |
| **Koreksi Nikotin** | Diabaikan / Tidak dihitung | Koreksi toleransi gula -15% bagi perokok aktif (GLUT4) [8] |
| **Skrining Prevensi** | Tidak tersedia | Instrument Skrining FINDRISC 10 Tahun [7] |
| **Konteks Pangan** | Basis data Barat / Internasional | Integrasi TKPI Kemenkes RI & 12 Resep Low-GI Nusantara |
| **Handling Objek Non-Makanan** | Error / Hasil deteksi palsu | Sistem deteksi error non-makanan (is_food: false) [9] |

---

## BAB II — TUJUAN DAN MANFAAT DIKEMBANGKANNYA PERANGKAT LUNAK

### 2.1 Tujuan Pengembangan
1. **Membangun AI Food Scanner Berbasis Multimodal Vision:** Mengembangkan fitur pemindai makanan menggunakan Google Gemini AI API [9] yang mampu mengenali jenis makanan/minuman dari foto dan menghitung kandungan gula, kalori, karbohidrat, serta protein secara otomatis merujuk pada standar BPOM RI [4] dan TKPI Kemenkes RI.
2. **Mengimplementasikan Algoritma Batas Gula Personal:** Menyusun mesin kalkulasi metabolik yang menghitung Berat Badan Ideal (BBI), Basal Metabolic Rate (BMR), dan Total Daily Energy Expenditure (TDEE) berdasarkan pedoman PERKENI 2024 [3], Kemenkes RI/WHO (5% dari TDEE) [5], dan ADA [6], lengkap dengan koreksi faktor risiko merokok [8].
3. **Mengintegrasikan Kalkulator Skrining FINDRISC:** Membangun modul skrining risiko diabetes 10 tahun ke depan berbasis 8 parameter FINDRISC yang tervalidasi untuk populasi Indonesia [7].
4. **Menyediakan Modul Edukasi Gizi Kontekstual:** Menyajikan basis data Indeks Glikemik (GI) 50+ bahan pangan Indonesia, 12 resep makanan rendah GI, artikel penangkal mitos diabetes, dan glosarium istilah medis.
5. **Membangun Habit Builder & Laporan Periodik:** Mengembangkan sistem pengingat kebiasaan sehat harian (minum air, olahraga, kontrol porsi) dan pemantauan statistik harian/mingguan untuk mendukung perubahan perilaku jangka panjang.

### 2.2 Manfaat Perangkat Lunak
- **Bagi Penyandang Diabetes & Individu Berisiko:** Memberikan kemudahan pemantauan nutrisi harian secara real-time, menyajikan warning level makanan visual (aman, waspada, bahaya), serta meningkatkan literasi gizi mandiri.
- **Bagi Tenaga dan Fasilitas Kesehatan:** Menyediakan catatan riwayat asupan gizi dan kepatuhan diet pasien yang terstruktur melalui laporan harian/mingguan guna mendukung pembuatan keputusan klinis saat konsultasi.
- **Bagi Ilmu Pengetahuan dan Kesehatan Digital:** Menjadi bukti penerapan (proof-of-concept) integrasi kecerdasan buatan generatif multimodal dalam domain gizi klinis serta mendukung program Transformasi Teknologi Kesehatan Kemenkes RI.

### 2.3 Kebaruan (Novelty) Solusi
GlukoLens menawarkan kebaruan pada empat aspek utama: (1) Integrasi pemindaian visual berbasis AI dengan algoritma klinis PERKENI, (2) Penghitungan variabel koreksi nikotin perokok terhadap sensitivitas insulin, (3) Skrining awal risiko diabetes FINDRISC terintegrasi, dan (4) Penolakan objek non-makanan secara otomatis dengan saran mitigasi terstruktur.

### 2.4 Keterkaitan dengan Sustainable Development Goals (SDGs)
Pengembangan GlukoLens mendukung pencapaian target SDGs 2030, khususnya **Tujuan 3 (Kehidupan Sehat dan Sejahtera)** melalui penurunan angka komplikasi penyakit tidak menular, serta **Tujuan 9 (Industri, Inovasi, dan Infrastruktur)** melalui pemanfaatan inovasi teknologi digital untuk layanan kesehatan masyarakat.

---

## BAB III — BATASAN PERANGKAT LUNAK YANG DIKEMBANGKAN

### 3.1 Batasan Platform dan Sistem Operasi
Aplikasi GlukoLens dikembangkan sebagai purwarupa perangkat lunak yang berjalan pada sistem operasi **Android (versi minimum Android 5.0 / API Level 21 ke atas)**. Aplikasi didistribusikan dalam format berkas installer APK (Android Package) untuk pengujian fungsional langsung pada perangkat smartphone fisik.

### 3.2 Batasan Fungsional dan Non-Fungsional
| No | Aspek Batasan | Deskripsi & Keterangan |
|---|---|---|
| 1 | **Analisis Minuman** | Pemindaian akurat untuk minuman kemasan bermerek yang memiliki label gizi. Estimasi untuk minuman racikan non-kemasan (seperti kopi atau teh buatan sendiri) bersifat perkiraan awal akibat keterbatasan analisis visual cairan. |
| 2 | **Konektivitas Internet** | Memerlukan koneksi internet aktif untuk melakukan panggilan API ke Google Gemini [9] dan pengiriman data ke Supabase BaaS [10]. Akses offline terbatas pada menampilkan dashboard dan cache data lokal. |
| 3 | **Sifat Rekomendasi Medis** | Hasil kalkulasi nutrisi dan saran mitigasi AI bersifat rekomendasi edukatif pendukung dan **bukan pengganti diagnosa medis resmi atau resep dokter**. |
| 4 | **Keamanan & Privasi Data** | Data profil pengguna tidak menyimpan rekam medis elektronik (RME) sensitif. Seluruh data disimpan terenkripsi di Supabase Cloud menggunakan standar Row Level Security (RLS) [10]. |
| 5 | **Cakupan Pengguna** | Algoritma difokuskan pada pengguna dewasa (usia >=18 tahun). Kasus medis kompleks (seperti diabetes gestational atau gagal ginjal kronis) tetap memerlukan konsultasi medis profesional. |

---

## BAB IV — METODOLOGI PENGEMBANGAN PERANGKAT LUNAK

### 4.1 Pendekatan Agile Development & Jadwal Sprint
Pengembangan GlukoLens menerapkan metodologi **Agile Development** dengan pendekatan siklus iteratif (Sprint). Metodologi ini dipilih untuk memfasilitasi integrasi berulang antara antarmuka Flutter, API AI Gemini, dan layanan backend Supabase berdasarkan hasil pengujian langsung.

| Sprint | Durasi | Fokus Pengembangan & Keluaran (Deliverables) Utama |
|---|---|---|
| **Sprint 1** | Minggu 1 | Inisialisasi arsitektur proyek Flutter (Provider), integrasi Supabase Auth, perancangan skema PostgreSQL, dan penyusunan Design System UI. |
| **Sprint 2** | Minggu 2 | Pengembangan formulir Wizard Profil Medis 7 langkah, implementasi algoritma BBI, BMR, TDEE (PERKENI 2024), dan kalkulator FINDRISC [3][7]. |
| **Sprint 3** | Minggu 3 | Integrasi modul AI Food Scanner menggunakan Gemini API [9], prompt engineering BPOM/TKPI, dan mekanisme model fallback. |
| **Sprint 4** | Minggu 4 | Pembuatan Dashboard utama (dual progress ring), meal timeline harian, laporan mingguan, dan fitur smoking tracker [8]. |
| **Sprint 5** | Minggu 5 | Pengembangan Modul Edukasi: Database GI 50+ bahan pangan, 12 resep Low-GI, artikel mitos diabetes, dan glosarium medis. |
| **Sprint 6** | Minggu 6 | UI Polishing (dukungan layar lipat Samsung Galaxy Z Fold 4), penanganan error non-makanan, analisis statis kode, dan kompilasi APK rilis. |

---

## DAFTAR PUSTAKA

[1] International Diabetes Federation, "IDF Diabetes Atlas Edisi ke-11," International Diabetes Federation, Brussels, Belgia, 2024.

[2] Kementerian Kesehatan Republik Indonesia, "Survei Kesehatan Indonesia (SKI) 2023 dalam Angka," BKPK Kemenkes RI, Jakarta, Indonesia, 2023.

[3] Perkumpulan Endokrinologi Indonesia (PERKENI), "Pedoman Pengelolaan dan Pencegahan Diabetes Melitus Tipe 2 Dewasa di Indonesia 2024," PB PERKENI, Jakarta, Indonesia, 2024.

[4] Badan Pengawas Obat dan Makanan Republik Indonesia, "Peraturan BPOM Nomor 22 Tahun 2021 tentang Pedoman Label Pangan Olahan," BPOM RI, Jakarta, Indonesia, 2021.

[5] Kementerian Kesehatan Republik Indonesia, "Pedoman Batas Konsumsi Gula, Garam, dan Lemak (GGL)," Kemenkes RI, Jakarta, Indonesia, 2022.

[6] American Diabetes Association Professional Practice Committee, "Standards of Care in Diabetes — 2025," Diabetes Care, vol. 48, suppl. 1, hal. S1–S352, Jan. 2025.

[7] R. S. Hidayat, A. Purwanto, dan N. L. Fitri, "Validasi dan Penerapan Finnish Diabetes Risk Score (FINDRISC) pada Masyarakat Indonesia," Jurnal Penyakit Dalam Indonesia, vol. 10, no. 2, hal. 89–96, Jun. 2023.

[8] M. A. Pratama, S. Rahayu, dan W. Utami, "Pengaruh Paparan Nikotin terhadap Resistensi Insulin dan Risiko Diabetes Melitus Tipe 2," Jurnal Kedokteran dan Kesehatan Indonesia, vol. 13, no. 1, hal. 45–52, Apr. 2022.

[9] Google, "Dokumentasi Resmi Gemini API untuk Pengembangan Kecerdasan Buatan Multimodal," Google AI for Developers, 2025.

[10] Supabase, "Dokumentasi Layanan Basis Data PostgreSQL dan Autentikasi Supabase," Supabase Cloud, 2025.
