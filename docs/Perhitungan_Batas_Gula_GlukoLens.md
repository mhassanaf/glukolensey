# Perhitungan Batas Gula Harian Personal GlukoLens

Algoritma GlukoLens menghitung batas gula harian melalui 5 tahapan kalkulasi yang disesuaikan dengan kondisi fisiologis (fisik) masing-masing pengguna. Pendekatan ini merujuk pada standar medis **PERKENI (2024)**, **WHO**, dan menambahkan kebaruan berupa **Koreksi Nikotin**.

---

## 1. Menghitung Berat Badan Ideal (BBI)
Langkah pertama adalah menentukan Berat Badan Ideal pengguna berdasarkan Rumus Broca yang dimodifikasi sesuai rekomendasi PERKENI.

**Rumus Umum:**
```text
BBI = (Tinggi Badan - 100) - [10% x (Tinggi Badan - 100)]
```
*Pengecualian:* Untuk pria dengan tinggi badan di bawah 160 cm atau wanita di bawah 150 cm, pengurang 10% dihilangkan. (Rumus menjadi: `Tinggi Badan - 100`).

## 2. Menghitung Kebutuhan Kalori Basal (KKB / BMR)
KKB adalah jumlah kalori mutlak yang dibutuhkan tubuh untuk fungsi dasar (seperti bernapas dan fungsi organ dalam) saat kondisi istirahat total.

*   **Pria:** `KKB = BBI x 30 kkal`
*   **Wanita:** `KKB = BBI x 25 kkal`

## 3. Menghitung Total Daily Energy Expenditure (TDEE)
TDEE adalah total kebutuhan energi harian setelah disesuaikan dengan aktivitas fisik dan faktor usia (dan/atau stres metabolik).

**Rumus:**
```text
TDEE = KKB + Faktor Aktivitas - Faktor Usia
```

**Ketetapan Faktor Aktivitas (% dari KKB):**
*   **Istirahat (Bed rest):** +10%
*   **Ringan (Pekerja kantoran, guru):** +20%
*   **Sedang (Mahasiswa, pekerja industri ringan):** +30%
*   **Berat (Petani, atlet, pekerja lapangan):** +40% hingga +50%

**Ketetapan Faktor Usia (% dari KKB):**
*   **Usia 40–59 tahun:** -5%
*   **Usia 60–69 tahun:** -10%
*   **Usia > 70 tahun:** -20%
*(Usia di bawah 40 tahun tidak mendapat pengurangan faktor usia)*

## 4. Menghitung Batas Gula Harian (Standar WHO & ADA)
Berdasarkan standar WHO dan American Diabetes Association (ADA), untuk mencegah lonjakan glukosa darah dan mencegah memburuknya resistensi insulin, konsumsi gula tambahan dibatasi maksimal **5% dari total kebutuhan energi harian (TDEE)**. Mengingat 1 gram gula (karbohidrat) menghasilkan kalori sebesar 4 kkal:

*   **Alokasi Kalori dari Gula:** `5% x TDEE`
*   **Batas Gula Normal (dalam gram):** `(5% x TDEE) / 4`

## 5. Penerapan Koreksi Nikotin (Khusus Perokok Aktif)
Sebagai *novelty* (kebaruan) sistem, GlukoLens menambahkan variabel koreksi nikotin. Studi menunjukkan bahwa paparan nikotin secara langsung memicu penurunan sensitivitas reseptor GLUT4, yang memperburuk resistensi insulin. Oleh karena itu, perokok aktif mendapat penalti pembatasan gula tambahan.

*   **Batas Gula Final (Perokok Aktif):** `Batas Gula Normal - 15%` (atau `Batas Gula Normal x 0,85`)
*   **Batas Gula Final (Bukan Perokok):** Sama dengan Batas Gula Normal.

---

## Contoh Studi Kasus Kalkulasi

**Profil Pengguna (Bapak Budi):**
*   Jenis Kelamin: Pria
*   Tinggi Badan: 170 cm
*   Usia: 45 tahun
*   Aktivitas: Ringan (Pekerja Kantoran)
*   Status: Perokok Aktif

**Simulasi Algoritma GlukoLens:**
1.  **BBI:** `(170 - 100) - [10% x (170 - 100)]` = 70 - 7 = **63 kg**
2.  **KKB (Pria):** `63 kg x 30 kkal` = **1.890 kkal**
3.  **TDEE:**
    *   Faktor Aktivitas (Ringan 20% dari KKB): `+378 kkal`
    *   Faktor Usia (45 tahun -> -5% dari KKB): `-94,5 kkal`
    *   *Total TDEE:* `1.890 + 378 - 94,5` = **2.173,5 kkal**
4.  **Batas Gula Normal (5% TDEE):** 
    *   `(5% x 2.173,5) / 4` = `108,6 kkal / 4` = **27,1 gram/hari**
5.  **Koreksi Nikotin (Perokok Aktif):**
    *   `27,1 gram - 15%` = **23 gram/hari** (Batas Final Aman)

**Kesimpulan:** 
Dengan perhitungan konvensional/generik, Bapak Budi mungkin akan berasumsi bahwa batas gulanya mengikuti batas umum 50 gram/hari. Namun, melalui algoritma medis terpersonalisasi dari **GlukoLens**, batas aman Bapak Budi dikalkulasi secara akurat pada angka **23 gram/hari** untuk mengompensasi risiko tambahan akibat merokok dan faktor usia.
