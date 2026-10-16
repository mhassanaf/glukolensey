import 'package:flutter/material.dart';
import '../models/education_models.dart';

class RecipeData {
  // ── 1. KATALOG 12 RESEP SEHAT RAMAH DIABETES ──
  static const List<RecipeItem> recipes = [
    // --- SARAPAN ---
    RecipeItem(
      id: 'rec_1',
      title: 'Oatmeal Kayu Manis & Chia Seed',
      description:
          'Sarapan hangat karbohidrat kompleks kaya serat beta-glukan untuk memperlambat penyerapan glukosa di pagi hari.',
      category: 'Sarapan',
      giValue: 55,
      giCategory: GICategory.low,
      calories: 280.0,
      carbsGrams: 42.0,
      proteinGrams: 9.5,
      fiberGrams: 7.0,
      prepTimeMinutes: 10,
      icon: Icons.breakfast_dining_rounded,
      tags: ['Tinggi Serat', 'Beta-Glukan', 'Cepat 10 Menit'],
      ingredients: [
        '4 sdm Rolled Oats utuh (40g)',
        '200 ml Air hangat / Susu skim tawar',
        '1 sdt Bubuk kayu manis (Cinnamon)',
        '1 sdm Chia seeds',
        '5 butir Kacang almond cincang (opsional)',
        '3 buah Buah beri segar / Stroberi'
      ],
      instructions: [
        'Seduh rolled oats dengan air hangat atau susu skim hangat selama 5 menit hingga melembut.',
        'Taburkan bubuk kayu manis dan chia seeds di atasnya, lalu aduk hingga merata.',
        'Hiasi dengan kacang almond cincang dan irisan buah beri segar.',
        'Sajikan hangat tanpa menambahkan gula pasir atau kental manis.'
      ],
    ),
    RecipeItem(
      id: 'rec_2',
      title: 'Telur Orak-Arik Bayam & Tomat',
      description:
          'Menu tinggi protein tanpa karbohidrat cepat serap yang menjaga kadar gula darah tetap datar di pagi hari.',
      category: 'Sarapan',
      giValue: 15,
      giCategory: GICategory.low,
      calories: 195.0,
      carbsGrams: 3.5,
      proteinGrams: 14.0,
      fiberGrams: 2.1,
      prepTimeMinutes: 8,
      icon: Icons.egg_alt_rounded,
      tags: ['Tinggi Protein', 'Bebas Karbo', 'Keto Friendly'],
      ingredients: [
        '2 butir Telur ayam segar',
        '1 genggam Daun bayam segar cincang',
        '1/2 buah Tomat merah dipotong dadu',
        '1 siung Bawang putih cincang halus',
        '1 sdt Minyak zaitun / Canola',
        'Sejumput Garam & lada hitam'
      ],
      instructions: [
        'Kocok telur dalam mangkuk kecil dengan sedikit garam dan lada hitam.',
        'Panaskan minyak zaitun di wajan anti-lengket dengan api sedang, tumis bawang putih hingga harum.',
        'Masukan potongan tomat dan daun bayam, tumis sebentar selama 1 menit hingga sedikit layu.',
        'Tuangkan kocokan telur, aduk pelan (orak-arik) hingga matang sempurna lalu angkat.'
      ],
    ),
    RecipeItem(
      id: 'rec_3',
      title: 'Roti Gandum Alpukat & Telur Rebus',
      description:
          'Kombinasi serat gandum utuh dan lemak tak jenuh dari alpukat yang memberikan efek kenyang bertahan lama.',
      category: 'Sarapan',
      giValue: 50,
      giCategory: GICategory.low,
      calories: 320.0,
      carbsGrams: 28.0,
      proteinGrams: 13.0,
      fiberGrams: 8.5,
      prepTimeMinutes: 12,
      icon: Icons.bakery_dining_rounded,
      tags: ['Lemak Sehat', 'Gandum Utuh', 'Kenyang Lama'],
      ingredients: [
        '1 lembar Roti gandum utuh (Whole Wheat)',
        '1/2 buah Alpukat matang dikerok halus',
        '1 butir Telur rebus (tingkat kematangan sesuai selera)',
        '1 sdt Air perasan jeruk nipis',
        'Sejumput Lada hitam & cabai bubuk'
      ],
      instructions: [
        'Panggang roti gandum utuh hingga sedikit renyah.',
        'Lumatkan alpukat dengan air perasan jeruk nipis dan sedikit garam dalam wadah.',
        'Oleskan alpukat lumat di atas permukaan roti gandum hangat.',
        'Letakkan irisan telur rebus di atasnya, taburi lada hitam dan cabai bubuk secukupnya.'
      ],
    ),

    // --- MAKAN SIANG ---
    RecipeItem(
      id: 'rec_4',
      title: 'Nasi Merah Pepes Ikan Kembung',
      description:
          'Menu lengkap khas Indonesia tinggi Omega-3 dari ikan kembung dipadu beras merah serat tinggi.',
      category: 'Makan Siang',
      giValue: 55,
      giCategory: GICategory.low,
      calories: 420.0,
      carbsGrams: 45.0,
      proteinGrams: 28.0,
      fiberGrams: 6.0,
      prepTimeMinutes: 30,
      icon: Icons.set_meal_rounded,
      tags: ['Omega-3 Tinggi', 'Resep Nusantara', 'Kukus Sehat'],
      ingredients: [
        '1 centong Nasi merah (100g)',
        '1 ekor Ikan kembung bersihkan (100g)',
        'Daun pisang untuk membungkus',
        'Bumbu halus: 3 bawang merah, 2 bawang putih, 1 kunyit, 1 jahe, 2 kemiri',
        'Daun kemangi, daun jeruk, serai memar, & irisan tomat hijau'
      ],
      instructions: [
        'Lumuri ikan kembung dengan perasan jeruk nipis dan bumbu halus hingga merata.',
        'Siapkan daun pisang, letakkan serai, daun jeruk, kemangi, tomat hijau, dan ikan kembung berbumbu.',
        'Bungkus rapat dan semat dengan lidi.',
        'Kukus selama 25 menit hingga matang sempurna. Sajikan bersama 1 centong nasi merah hangat dan lalapan timun.'
      ],
    ),
    RecipeItem(
      id: 'rec_5',
      title: 'Nasi Jagung Ayam Panggang & Tumis Buncis',
      description:
          'Pengganti nasi putih super aman (GI 32) disajikan dengan dada ayam panggang herbal dan buncis tinggi serat.',
      category: 'Makan Siang',
      giValue: 32,
      giCategory: GICategory.low,
      calories: 380.0,
      carbsGrams: 36.0,
      proteinGrams: 32.0,
      fiberGrams: 7.5,
      prepTimeMinutes: 25,
      icon: Icons.dinner_dining_rounded,
      tags: ['Super Low GI', 'Bebas Nasi Putih', 'Dada Ayam tanpa Kulit'],
      ingredients: [
        '1 centong Nasi jagung kukus (100g)',
        '100g Dada ayam tanpa kulit',
        '1 genggam Buncis potong 3 cm',
        '1 siung Bawang putih & merah cincang',
        '1 sdt Ketumbar bubuk & sedikit kecap asin rendah natrium',
        '1 sdt Minyak wijen / zaitun'
      ],
      instructions: [
        'Marinasi dada ayam dengan ketumbar, bawang putih halus, dan kecap asin rendah natrium selama 10 menit.',
        'Panggang dada ayam di teflon dengan sedikit minyak zaitun hingga matang dan berwarna kecokelatan.',
        'Tumis buncis dengan irisan bawang merah dan bawang putih hingga setengah renyah (al dente).',
        'Sajikan nasi jagung hangat, dada ayam panggang irisan, dan tumis buncis.'
      ],
    ),
    RecipeItem(
      id: 'rec_6',
      title: 'Salad Tahu Panggang & Sayuran Segar',
      description:
          'Pilihan vegetarian bergizi tinggi protein nabati isolat isoflavon yang meningkatkan sensitivitas insulin.',
      category: 'Makan Siang',
      giValue: 18,
      giCategory: GICategory.low,
      calories: 250.0,
      carbsGrams: 12.0,
      proteinGrams: 18.0,
      fiberGrams: 6.0,
      prepTimeMinutes: 15,
      icon: Icons.eco_rounded,
      tags: ['Vegetarian', 'Isoflavon Kedelai', 'Rendah Kalori'],
      ingredients: [
        '150g Tahu putih padat dipotong dadu',
        '1 genggam Selada segar & kol ungu irisan',
        '1/2 buah Mentimun potong tipis',
        '1/2 buah Wortel serut halus',
        'Dressing: 1 sdm Minyak zaitun + 1 sdt Perasan lemon + 1/2 sdt Wijen sangrai'
      ],
      instructions: [
        'Panggang dadu tahu di wajan teflon tanpa minyak banyak hingga berkulit emas kecokelatan.',
        'Campurkan selada, kol ungu, mentimun, dan wortel serut dalam mangkuk besar.',
        'Tambahkan tahu panggang di atas sayuran.',
        'Siram dengan dressing perasan lemon dan minyak zaitun, lalu aduk rata sebelum dinikmati.'
      ],
    ),

    // --- MAKAN MALAM ---
    RecipeItem(
      id: 'rec_7',
      title: 'Sup Ayam Brokoli & Wortel',
      description:
          'Makan malam hangat yang ringan di pencernaan namun kaya vitamin C, zinc, dan serat pencegah gula darah melonjak malam hari.',
      category: 'Makan Malam',
      giValue: 35,
      giCategory: GICategory.low,
      calories: 280.0,
      carbsGrams: 18.0,
      proteinGrams: 26.0,
      fiberGrams: 5.0,
      prepTimeMinutes: 20,
      icon: Icons.soup_kitchen_rounded,
      tags: ['Hangat & Ringan', 'Kaya Vitamin C', 'Hidrasi Malam'],
      ingredients: [
        '100g Daging ayam potong (dada/paha tanpa kulit)',
        '1/2 bonggol Brokoli potong per kuntum',
        '1/2 buah Wortel potong bulat',
        '2 siung Bawang putih digeprek',
        '1 batang Seledri & daun bawang irisan',
        '500 ml Air kaldu bening',
        'Garam, lada putih, & pala bubuk secukupnya'
      ],
      instructions: [
        'Rebus air kaldu dan bawang putih geprek hingga mendidih.',
        'Masukkan potongan daging ayam, masak hingga empuk dan keluar aroma gurih.',
        'Masukkan wortel dan brokoli, masak sebentar selama 3-4 menit agar sayuran tetap segar dan tidak terlalu lembek.',
        'Bumbui dengan garam, lada, pala, lalu taburi seledri dan daun bawang sebelum diangkat.'
      ],
    ),
    RecipeItem(
      id: 'rec_8',
      title: 'Tumis Tempe Kecap Sayur Kol & Buncis',
      description:
          'Lauk ekonomis tinggi serat & prebiotik fermented tempe yang menyehatkan mikrobioma usus penderita diabetes.',
      category: 'Makan Malam',
      giValue: 40,
      giCategory: GICategory.low,
      calories: 310.0,
      carbsGrams: 22.0,
      proteinGrams: 20.0,
      fiberGrams: 8.0,
      prepTimeMinutes: 15,
      icon: Icons.restaurant_menu_rounded,
      tags: ['Prebiotik Fermentasi', 'Ekonomis Sehat', 'Serat Unggul'],
      ingredients: [
        '150g Tempe potong korek api (dikukus sebentar)',
        '1 genggam Kol irisan kasar',
        '5 batang Buncis potong serong',
        '1 sdt Kecap manis rendah kalori / stevia liquid',
        '2 bawang merah & 1 bawang putih irisan',
        '1 cabai merah irisan (opsional)'
      ],
      instructions: [
        'Kukus tempe sebentar agar lembut tanpa perlu digoreng deep-fry.',
        'Tumis bawang merah, bawang putih, dan cabai merah dengan sedikit minyak hingga harum.',
        'Masukkan buncis dan kol, tumis hingga layu.',
        'Masukkan tempe kukus, tambahkan kecap manis rendah kalori dan sedikit air. Aduk rata hingga bumbu meresap.'
      ],
    ),
    RecipeItem(
      id: 'rec_9',
      title: 'Ikan Panggang Bumbu Kuning & Lalapan',
      description:
          'Lauk malam rendah lemak jenuh kaya kunyit anti-inflamasi alami pembantu redakan resistensi insulin.',
      category: 'Makan Malam',
      giValue: 15,
      giCategory: GICategory.low,
      calories: 265.0,
      carbsGrams: 5.0,
      proteinGrams: 30.0,
      fiberGrams: 3.0,
      prepTimeMinutes: 20,
      icon: Icons.kebab_dining_rounded,
      tags: ['Kunyit Anti-Inflamasi', 'Bebas Karbo Berlebih', 'Tinggi Protein'],
      ingredients: [
        '150g Fillet ikan nila / gurame / kakap',
        'Bumbu kuning: Kunyit, jahe, ketumbar, kemiri, bawang putih, garam',
        '1 sdt Air perasan jeruk nipis',
        'Lalapan: Mentimun irisan, daun kemangi, & tomat merah'
      ],
      instructions: [
        'Haluskan bumbu kuning dan campurkan dengan air perasan jeruk nipis.',
        'Baluri fillet ikan dengan bumbu kuning hingga merata.',
        'Panggang ikan di wajan teflon atau oven hingga matang di kedua sisi.',
        'Sajikan hangat bersama lalapan mentimun segar, kemangi, dan irisan tomat.'
      ],
    ),

    // --- CEMILAN ---
    RecipeItem(
      id: 'rec_10',
      title: 'Edamame Rebus Garam Laut',
      description:
          'Cemilan sore sempurna bebas gula dengan indeks glikemik sangat rendah (GI 18) dan kaya kandungan protein serta serat.',
      category: 'Cemilan',
      giValue: 18,
      giCategory: GICategory.low,
      calories: 120.0,
      carbsGrams: 9.0,
      proteinGrams: 11.0,
      fiberGrams: 5.0,
      prepTimeMinutes: 10,
      icon: Icons.grass_rounded,
      tags: ['Cemilan Sore', 'Super Low GI', 'Kaya Protein'],
      ingredients: [
        '150g Polong edamame segar/beku',
        '500 ml Air untuk merebus',
        '1/2 sdt Garam laut (Sea salt)'
      ],
      instructions: [
        'Didihkan air dalam panci bersama 1/2 sdt garam laut.',
        'Masukkan edamame polong dan rebus selama 5-6 menit.',
        'Tiriskan dan sajikan edamame hangat sebagai camilan pendamping teh tawar sore hari.'
      ],
    ),
    RecipeItem(
      id: 'rec_11',
      title: 'Smoothie Alpukat Beri Tanpa Gula',
      description:
          'Minuman creamy kaya asam lemak tak jenuh tunggal dan antioksidan yang menjaga kestabilan energi tanpa gula tambahan.',
      category: 'Cemilan',
      giValue: 25,
      giCategory: GICategory.low,
      calories: 160.0,
      carbsGrams: 11.0,
      proteinGrams: 3.5,
      fiberGrams: 6.5,
      prepTimeMinutes: 5,
      icon: Icons.local_drink_rounded,
      tags: ['Tanpa Gula Tambahan', 'Antioksidan Tinggi', 'Segar & Creamy'],
      ingredients: [
        '1/2 buah Alpukat matang',
        '4 buah Stroberi beku / Blueberry',
        '150 ml Air es / Susu almond tawar (Unsweetened Almond Milk)',
        'Es batu secukupnya'
      ],
      instructions: [
        'Masukkan alpukat, stroberi beku, susu almond tawar, dan es batu ke dalam blender.',
        'Blender dengan kecepatan tinggi hingga tekstur halus dan kental.',
        'Tuang ke gelas saji dan segera nikmati dingin tanpa perlu gula atau pemanis.'
      ],
    ),
    RecipeItem(
      id: 'rec_12',
      title: 'Kacang Almond Panggang & Apel Hijau',
      description:
          'Kombinasi camilan garing renyah asam-manis serat pektin apel hijau yang menghambat pencernaan karbohidrat.',
      category: 'Cemilan',
      giValue: 38,
      giCategory: GICategory.low,
      calories: 180.0,
      carbsGrams: 16.0,
      proteinGrams: 5.0,
      fiberGrams: 4.8,
      prepTimeMinutes: 5,
      icon: Icons.apple_rounded,
      tags: ['Serat Pektin', 'Kacang Renyah', 'Praktis Bebas Masak'],
      ingredients: [
        '1/2 buah Apel hijau (Malang/Granny Smith) potong wedges',
        '10 butir Kacang almond panggang tawar (unsalted)'
      ],
      instructions: [
        'Cuci bersih apel hijau dan potong menjadi wedges tipis (biarkan kulitnya untuk serat maksimal).',
        'Sajikan potong apel hijau bersama 10 butir kacang almond panggang.',
        'Kunyah secara perlahan untuk efek kenyang maksimal.'
      ],
    ),
  ];

  // ── 2. DATABASE 50+ INDEKS GLIKEMIK BAHAN MAKANAN INDONESIA ──
  static const List<GIItem> giDatabase = [
    GIItem(id: 'gi_1', name: 'Nasi Jagung Kukus', category: 'Beras & Serealia', giValue: 32, giCategory: GICategory.low, calories: 150, carbsGrams: 31.7, fiberGrams: 4.2, proteinGrams: 3.5, portionNote: '1 centong (100g) — Alternatif nasi terbaik'),
    GIItem(id: 'gi_2', name: 'Beras Hitam', category: 'Beras & Serealia', giValue: 42, giCategory: GICategory.low, calories: 160, carbsGrams: 34.0, fiberGrams: 4.8, proteinGrams: 4.2, portionNote: '1 centong (100g) — Kaya antosianin tinggi'),
    GIItem(id: 'gi_3', name: 'Nasi Shirataki / Konjac', category: 'Beras & Serealia', giValue: 15, giCategory: GICategory.low, calories: 15, carbsGrams: 3.0, fiberGrams: 3.0, proteinGrams: 0.2, portionNote: '1 porsi (100g) — Hampir nol kalori & nol gula'),
    GIItem(id: 'gi_4', name: 'Beras Merah Kukus', category: 'Beras & Serealia', giValue: 55, giCategory: GICategory.low, calories: 149, carbsGrams: 32.5, fiberGrams: 3.0, proteinGrams: 3.0, portionNote: '1 centong (100g) — Pilihan populer serat tinggi'),
    GIItem(id: 'gi_5', name: 'Rolled Oats Utuh', category: 'Beras & Serealia', giValue: 55, giCategory: GICategory.low, calories: 150, carbsGrams: 27.0, fiberGrams: 4.0, proteinGrams: 5.0, portionNote: '4 sdm (40g kering) — Kaya beta-glukan'),
    GIItem(id: 'gi_6', name: 'Beras Cokelat / Brown Rice', category: 'Beras & Serealia', giValue: 68, giCategory: GICategory.medium, calories: 155, carbsGrams: 33.0, fiberGrams: 2.5, proteinGrams: 3.2, portionNote: '1 centong (100g) — Batasi porsi'),
    GIItem(id: 'gi_7', name: 'Nasi Putih Panas', category: 'Beras & Serealia', giValue: 73, giCategory: GICategory.high, calories: 175, carbsGrams: 40.0, fiberGrams: 0.4, proteinGrams: 3.0, portionNote: '1 centong (100g) — Hindari / Dinginkan dulu'),
    GIItem(id: 'gi_8', name: 'Nasi Putih Dingin (Resistant Starch)', category: 'Beras & Serealia', giValue: 58, giCategory: GICategory.medium, calories: 160, carbsGrams: 38.0, fiberGrams: 2.0, proteinGrams: 3.0, portionNote: '1 centong (100g) — Pati resisten lebih aman'),
    GIItem(id: 'gi_9', name: 'Beras Ketan', category: 'Beras & Serealia', giValue: 86, giCategory: GICategory.high, calories: 190, carbsGrams: 44.0, fiberGrams: 0.5, proteinGrams: 3.5, portionNote: '1 porsi (100g) — Lonjakan gula cepat'),
    GIItem(id: 'gi_10', name: 'Roti Tawar Putih', category: 'Beras & Serealia', giValue: 75, giCategory: GICategory.high, calories: 130, carbsGrams: 24.0, fiberGrams: 0.8, proteinGrams: 4.0, portionNote: '2 lembar (50g) — Tepung terigu olahan'),
    GIItem(id: 'gi_11', name: 'Roti Gandum Utuh (Whole Wheat)', category: 'Beras & Serealia', giValue: 50, giCategory: GICategory.low, calories: 120, carbsGrams: 20.0, fiberGrams: 3.5, proteinGrams: 5.0, portionNote: '2 lembar (50g) — Lebih aman & padat serat'),

    GIItem(id: 'gi_12', name: 'Singkong Rebus', category: 'Umbi-umbian', giValue: 46, giCategory: GICategory.low, calories: 146, carbsGrams: 34.0, fiberGrams: 1.8, proteinGrams: 1.2, portionNote: '1 potong sedang (100g)'),
    GIItem(id: 'gi_13', name: 'Talas Rebus', category: 'Umbi-umbian', giValue: 54, giCategory: GICategory.low, calories: 120, carbsGrams: 27.0, fiberGrams: 4.1, proteinGrams: 1.5, portionNote: '1 potong sedang (100g) — Karbo lambat cerna'),
    GIItem(id: 'gi_14', name: 'Ubi Ungu Kukus', category: 'Umbi-umbian', giValue: 62, giCategory: GICategory.medium, calories: 123, carbsGrams: 28.0, fiberGrams: 3.3, proteinGrams: 1.4, portionNote: '1 buah kecil (100g) — Kaya antosianin'),
    GIItem(id: 'gi_15', name: 'Ubi Jalar Rebus (Kuning/Oranye)', category: 'Umbi-umbian', giValue: 63, giCategory: GICategory.medium, calories: 115, carbsGrams: 26.0, fiberGrams: 3.0, proteinGrams: 1.6, portionNote: '1 buah kecil (100g) — Kaya Vitamin A'),
    GIItem(id: 'gi_16', name: 'Kentang Rebus dengan Kulit', category: 'Umbi-umbian', giValue: 65, giCategory: GICategory.medium, calories: 87, carbsGrams: 20.0, fiberGrams: 2.2, proteinGrams: 2.0, portionNote: '1 buah sedang (100g)'),
    GIItem(id: 'gi_17', name: 'Kentang Goreng (French Fries)', category: 'Umbi-umbian', giValue: 82, giCategory: GICategory.high, calories: 312, carbsGrams: 41.0, fiberGrams: 3.8, proteinGrams: 3.4, portionNote: '1 porsi (100g) — Hindari (Minyak & GI tinggi)'),

    GIItem(id: 'gi_18', name: 'Alpukat Segar', category: 'Buah-buahan', giValue: 15, giCategory: GICategory.low, calories: 160, carbsGrams: 8.5, fiberGrams: 6.7, proteinGrams: 2.0, portionNote: '1/2 buah (100g) — Superfood lemak sehat'),
    GIItem(id: 'gi_19', name: 'Jambu Biji Merah', category: 'Buah-buahan', giValue: 19, giCategory: GICategory.low, calories: 68, carbsGrams: 14.0, fiberGrams: 5.4, proteinGrams: 2.6, portionNote: '1 buah sedang (100g) — Tinggi Vitamin C & serat'),
    GIItem(id: 'gi_20', name: 'Apel Hijau (Malang)', category: 'Buah-buahan', giValue: 36, giCategory: GICategory.low, calories: 52, carbsGrams: 13.8, fiberGrams: 2.4, proteinGrams: 0.3, portionNote: '1 buah sedang (100g) — Pektin penghambat gula'),
    GIItem(id: 'gi_21', name: 'Buah Naga Merah', category: 'Buah-buahan', giValue: 37, giCategory: GICategory.low, calories: 60, carbsGrams: 13.0, fiberGrams: 2.9, proteinGrams: 1.2, portionNote: '1 potong (100g) — Antioksidan alami'),
    GIItem(id: 'gi_22', name: 'Jeruk Segar', category: 'Buah-buahan', giValue: 43, giCategory: GICategory.low, calories: 47, carbsGrams: 11.7, fiberGrams: 2.4, proteinGrams: 0.9, portionNote: '1 buah sedang (100g) — Makan utuh, jangan di-jus'),
    GIItem(id: 'gi_23', name: 'Pisang Ambon / Raja (Setengah Matang)', category: 'Buah-buahan', giValue: 51, giCategory: GICategory.low, calories: 89, carbsGrams: 22.8, fiberGrams: 2.6, proteinGrams: 1.1, portionNote: '1 buah kecil (100g) — Jangan terlalu matang'),
    GIItem(id: 'gi_24', name: 'Pepaya Matang', category: 'Buah-buahan', giValue: 60, giCategory: GICategory.medium, calories: 43, carbsGrams: 10.8, fiberGrams: 1.7, proteinGrams: 0.5, portionNote: '1 potong sedang (100g) — Porsi sedang'),
    GIItem(id: 'gi_25', name: 'Nanas Segar', category: 'Buah-buahan', giValue: 66, giCategory: GICategory.medium, calories: 50, carbsGrams: 13.0, fiberGrams: 1.4, proteinGrams: 0.5, portionNote: '1 potong kecil (80g) — Mengandung bromelain'),
    GIItem(id: 'gi_26', name: 'Semangka Segar', category: 'Buah-buahan', giValue: 72, giCategory: GICategory.high, calories: 30, carbsGrams: 7.5, fiberGrams: 0.4, proteinGrams: 0.6, portionNote: '1 potong (100g) — GI tinggi namun Bebas Glikemik rendah'),

    GIItem(id: 'gi_27', name: 'Mentimun Segar', category: 'Sayuran', giValue: 15, giCategory: GICategory.low, calories: 15, carbsGrams: 3.6, fiberGrams: 0.5, proteinGrams: 0.7, portionNote: '1 buah (100g) — Sangat aman'),
    GIItem(id: 'gi_28', name: 'Bayam Hijau Kukus/Rebus', category: 'Sayuran', giValue: 15, giCategory: GICategory.low, calories: 23, carbsGrams: 3.6, fiberGrams: 2.2, proteinGrams: 2.9, portionNote: '1 mangkuk (100g) — Kaya zat besi & lutein'),
    GIItem(id: 'gi_29', name: 'Brokoli Kukus', category: 'Sayuran', giValue: 15, giCategory: GICategory.low, calories: 34, carbsGrams: 6.6, fiberGrams: 2.6, proteinGrams: 2.8, portionNote: '1 mangkuk (100g) — Kaya sulforafan anti-diabetes'),
    GIItem(id: 'gi_30', name: 'Tomat Merah Segar', category: 'Sayuran', giValue: 15, giCategory: GICategory.low, calories: 18, carbsGrams: 3.9, fiberGrams: 1.2, proteinGrams: 0.9, portionNote: '1 buah sedang (100g) — Kaya likopen'),
    GIItem(id: 'gi_31', name: 'Terong Hijau / Ungu Tumis', category: 'Sayuran', giValue: 20, giCategory: GICategory.low, calories: 25, carbsGrams: 5.8, fiberGrams: 3.0, proteinGrams: 1.0, portionNote: '1 mangkuk (100g)'),
    GIItem(id: 'gi_32', name: 'Buncis Rebus', category: 'Sayuran', giValue: 30, giCategory: GICategory.low, calories: 31, carbsGrams: 7.0, fiberGrams: 3.4, proteinGrams: 1.8, portionNote: '1 mangkuk (100g) — Penyeimbang gula darah'),
    GIItem(id: 'gi_33', name: 'Wortel Rebus', category: 'Sayuran', giValue: 39, giCategory: GICategory.low, calories: 41, carbsGrams: 9.6, fiberGrams: 2.8, proteinGrams: 0.9, portionNote: '1 mangkuk (100g) — Kaya Beta-Karoten'),
    GIItem(id: 'gi_34', name: 'Jagung Manis Rebus', category: 'Sayuran', giValue: 52, giCategory: GICategory.low, calories: 96, carbsGrams: 21.0, fiberGrams: 2.4, proteinGrams: 3.4, portionNote: '1/2 buah (100g) — Pengganti sebagian nasi'),

    GIItem(id: 'gi_35', name: 'Tempe Kukus / Bacem Stevia', category: 'Protein', giValue: 15, giCategory: GICategory.low, calories: 193, carbsGrams: 9.0, fiberGrams: 1.4, proteinGrams: 20.0, portionNote: '2 potong (100g) — Protein nabati fermentasi terbaik'),
    GIItem(id: 'gi_36', name: 'Tahu Putih Kukus', category: 'Protein', giValue: 15, giCategory: GICategory.low, calories: 76, carbsGrams: 1.9, fiberGrams: 0.3, proteinGrams: 8.1, portionNote: '2 potong (100g) — Sangat rendah karbohidrat'),
    GIItem(id: 'gi_37', name: 'Kacang Edamame Rebus', category: 'Protein', giValue: 18, giCategory: GICategory.low, calories: 122, carbsGrams: 9.9, fiberGrams: 5.2, proteinGrams: 11.0, portionNote: '1 mangkuk kecil (100g)'),
    GIItem(id: 'gi_38', name: 'Kacang Tanah Sangrai', category: 'Protein', giValue: 14, giCategory: GICategory.low, calories: 567, carbsGrams: 16.0, fiberGrams: 8.5, proteinGrams: 25.8, portionNote: '1 genggam (30g) — Perhatikan porsi kalori'),
    GIItem(id: 'gi_39', name: 'Kacang Almond Panggang', category: 'Protein', giValue: 15, giCategory: GICategory.low, calories: 579, carbsGrams: 21.0, fiberGrams: 12.5, proteinGrams: 21.0, portionNote: '10-15 butir (20g) — Kaya Magnesium & Lemak Sehat'),
    GIItem(id: 'gi_40', name: 'Ikan Kembung Panggang / Pepes', category: 'Protein', giValue: 0, giCategory: GICategory.low, calories: 167, carbsGrams: 0.0, fiberGrams: 0.0, proteinGrams: 22.0, portionNote: '1 ekor (100g) — Super Omega-3 lokal murah'),
    GIItem(id: 'gi_41', name: 'Dada Ayam Tanpa Kulit', category: 'Protein', giValue: 0, giCategory: GICategory.low, calories: 165, carbsGrams: 0.0, fiberGrams: 0.0, proteinGrams: 31.0, portionNote: '1 potong (100g) — Murni protein pembangun otot'),
    GIItem(id: 'gi_42', name: 'Telur Ayam Rebus', category: 'Protein', giValue: 0, giCategory: GICategory.low, calories: 155, carbsGrams: 1.1, fiberGrams: 0.0, proteinGrams: 12.6, portionNote: '2 butir (100g) — Nol efek pada kenaikan gula'),

    GIItem(id: 'gi_43', name: 'Stevia Liquid / Pemanis Nol Kalori', category: 'Gula & Pemanis', giValue: 0, giCategory: GICategory.low, calories: 0, carbsGrams: 0.0, fiberGrams: 0.0, proteinGrams: 0.0, portionNote: 'Secukupnya — Aman 100% tanpa respon insulin'),
    GIItem(id: 'gi_44', name: 'Gula Merah Kelapa', category: 'Gula & Pemanis', giValue: 35, giCategory: GICategory.low, calories: 380, carbsGrams: 93.0, fiberGrams: 0.0, proteinGrams: 0.4, portionNote: '1 sdt (5g) — GI lebih rendah dari gula pasir'),
    GIItem(id: 'gi_45', name: 'Murni Madu Hutan (Raw Honey)', category: 'Gula & Pemanis', giValue: 55, giCategory: GICategory.low, calories: 304, carbsGrams: 82.0, fiberGrams: 0.2, proteinGrams: 0.3, portionNote: '1 sdt (7g) — Gunakan sangat terbatas'),
    GIItem(id: 'gi_46', name: 'Gula Aren Asli', category: 'Gula & Pemanis', giValue: 62, giCategory: GICategory.medium, calories: 375, carbsGrams: 92.0, fiberGrams: 0.0, proteinGrams: 0.0, portionNote: '1 sdt (5g) — Konsumsi sangat terbatas'),
    GIItem(id: 'gi_47', name: 'Gula Pasir Putih (Sukrosa)', category: 'Gula & Pemanis', giValue: 68, giCategory: GICategory.medium, calories: 387, carbsGrams: 100.0, fiberGrams: 0.0, proteinGrams: 0.0, portionNote: '1 sdt (5g) — Hindari / Sangat batasi (<25g/hari)'),
    GIItem(id: 'gi_48', name: 'Sirup Jagung Tinggi Fruktosa (HFCS)', category: 'Gula & Pemanis', giValue: 85, giCategory: GICategory.high, calories: 281, carbsGrams: 76.0, fiberGrams: 0.0, proteinGrams: 0.0, portionNote: 'Biasa di boba/kemasan — Hindari total'),
  ];

  // ── 3. ARTIKEL EDUKASI & PELURUSAN MITOS DIABETES ──
  static const List<EducationArticle> articles = [
    // ARTIKEL UTAMA: APA ITUS INDEKS GLIKEMIK (GI)?
    EducationArticle(
      id: 'art_gi_master',
      title: 'Apa itu Indeks Glikemik (GI)? Penjelasan Lengkap Skala 0-100, Cara Kerja & Manfaatnya',
      subtitle: 'Panduan lengkap memahami Indeks Glikemik: Gimana, Bagaimana, Kenapa, dan Buat Apa penting bagi penderita diabetes.',
      category: 'Apa itu GI?',
      icon: Icons.lightbulb_rounded,
      readTime: '6 mnt baca',
      sections: [
        ArticleSection(
          heading: '1. Apa itu Indeks Glikemik (GI)?',
          body: 'Indeks Glikemik (Glycemic Index / GI) adalah skala indikator medis berangka 0 sampai 100 yang mengukur seberapa cepat dan tinggi suatu makanan berkarbohidrat meningkatkan kadar gula darah (glukosa) setelah dikonsumsi.\n\nSebagai tolok ukur standar: Glukosa murni (gula murni) diberi skor angka tertinggi yaitu 100. Semakin tinggi nilai GI suatu makanan, semakin cepat makanan tersebut diubah menjadi gula dalam darah.',
        ),
        ArticleSection(
          heading: '2. Gimana & Bagaimana Cara Kerja GI dalam Tubuh?',
          body: 'Saat Anda makan karbohidrat, sistem pencernaan memecah karbohidrat menjadi molekul glukosa yang masuk ke aliran darah.\n\n- Makanan GI Tinggi (>70) dicerna dan diserap SANGAT CEPAT oleh usus. Hal ini memicu lonjakan gula darah mendadak (Spike Glukosa) yang memaksa pankreas memproduksi insulin dalam jumlah besar secara tiba-tiba.\n\n- Makanan GI Rendah (<55) memiliki ikatan karbohidrat kompleks atau kaya serat/protein. Makanan ini dicerna perlahan-lahan (Slow Release), sehingga glukosa dilepaskan secara bertahap dan tenang ke dalam darah.',
        ),
        ArticleSection(
          heading: '3. Kenapa GI Sangat Penting bagi Penderita Diabetes?',
          body: 'Pada penderita Diabetes Tipe 1, Tipe 2, maupun Prediabetes, fungsi hormon insulin terganggu atau jumlahnya kurang.\n\nJika penderita diabetes sering mengonsumsi makanan GI tinggi, gula darah akan sering melonjak tajam lalu anjlok drastis (Rollercoaster Glukosa). Ini menyebabkan: pembuluh darah rusak, mudah lelah, lapar terus-menerus, dan risiko komplikasi ginjal, mata, serta jantung.\n\nMakanan GI rendah menjaga grafik gula darah tetap datar dan stabil sepanjang hari!',
        ),
        ArticleSection(
          heading: '4. Klasifikasi Skala GI (0 - 100)',
          body: '🟢 Rendah (GI < 55): Sangat Baik & Direkomendasikan (Nasi Jagung, Beras Merah, Alpukat, Bayam, Tempe).\n🟡 Sedang (GI 56 - 69): Perlu Dibatasi Porsinya (Ubi Jalar, Pisang, Nasi Dingin).\n🔴 Tinggi (GI > 70): Hindari / Sangat Dibatasi (Nasi Putih Panas, Roti Tawar, Minuman Manis, Boba).',
        ),
        ArticleSection(
          heading: '5. Buat Apa & Gimana Cara Menggunakan GI Sehari-hari?',
          body: 'Gunakan tabel database GI di GlukoLens saat memilih menu makan!\n\nTIPS PRAKTIS:\n1. Ganti bahan GI tinggi dengan alternatif GI rendah (misal: nasi putih diganti nasi merah/jagung).\n2. Jika terpaksa makan makanan GI tinggi, gabungkan dengan lauk tinggi serat (buncis/bayam) dan protein (tahu/pepes ikan) untuk memperlambat respon GI keseluruhannya.',
          tipNote: 'Rujukan Medis Valid: PERKENI Konsensus DM Tipe 2, ADA Standards of Care, & WHO Guidelines on Sugars Intake.',
        ),
      ],
    ),
    EducationArticle(
      id: 'art_1',
      title: 'Mitos vs Fakta: Benarkah Penderita Diabetes Tidak Boleh Makan Gula Sama Sekali?',
      subtitle: 'Memahami fakta medis konsumsi gula dan batas aman harian dari Kemenkes RI & WHO.',
      category: 'Mitos vs Fakta',
      icon: Icons.fact_check_rounded,
      readTime: '3 mnt baca',
      sections: [
        ArticleSection(
          heading: '🔴 Mitos yang Beredar',
          body: '"Penderita diabetes harus pantang total semua makanan manis dan tidak boleh menyentuh gula sedikit pun seumur hidup."',
        ),
        ArticleSection(
          heading: '🟢 Fakta Medis Sebenarnya',
          body: 'Penderita diabetes masih BISA mengonsumsi gula dalam jumlah terbatas dan terukur. Menurut rekomendasi resmi Kementerian Kesehatan RI & PERKENI (Perkumpulan Endokrinologi Indonesia), batas aman gula tambahan (free sugars) bagi diabetesi adalah maksimal 25 gram per hari (sekitar 2 sendok makan).\n\nKuncinya adalah mengontrol TOTAL akumulasi karbohidrat dan memilih gula kompleks alami (seperti buah utuh) daripada gula cair olahan yang memicu spike insulin cepat.',
          tipNote: 'Tip GlukoLens: Gunakan pemanis alami nol kalori (seperti Stevia) untuk teh atau kopi harian Anda agar jatah gula tetap aman.',
        ),
      ],
    ),
    EducationArticle(
      id: 'art_2',
      title: 'Benarkah Nasi Dingin Lebih Aman Dibanding Nasi Panas?',
      subtitle: 'Penjelasan sains Pati Resisten (Resistant Starch) dan dampaknya pada respon lonjakan gula darah.',
      category: 'Mitos vs Fakta',
      icon: Icons.rice_bowl_rounded,
      readTime: '4 mnt baca',
      sections: [
        ArticleSection(
          heading: '🔴 Mitos / Mitos Sebagian',
          body: '"Nasi dingin tidak mengandung gula sama sekali sehingga boleh dimakan sebanyak-banyaknya."',
        ),
        ArticleSection(
          heading: '🟢 Penjelasan Ilmiah Medis',
          body: 'FAKTA! Nasi putih yang telah dimasak lalu didinginkan di kulkas (suhu 4°C) selama 12-24 jam mengalami proses retrogradasi pati. Proses ini mengubah sebagian pati biasa menjadi Pati Resisten (Resistant Starch type 3).\n\nPati resisten tidak bisa dicerna oleh usus halus sehingga tidak langsung diubah menjadi glukosa darah, melainkan menjadi makanan bagi bakteri baik di usus besar. Hal ini menurunkan nilai Indeks Glikemik nasi dari ~73 (panas) menjadi ~58 (setelah didinginkan).\n\nNamun ingat: Kalori nasi dingin tetap ada! Anda tetap harus membatasi porsinya (misal 1 centong / 100 gram).',
          tipNote: 'Trik Kuliner: Masak nasi putih, simpan di kulkas semalaman, lalu hangatkan sebentar sebelum dimakan. Teksturnya tetap enak dan respon gula darah lebih stabil!',
        ),
      ],
    ),
    EducationArticle(
      id: 'art_3',
      title: 'Panduan Cerdas Membaca Label Kemasan (Informasi Nilai Gizi)',
      subtitle: 'Jangan terkecoh klaim "Rendah Gula" di kemasan depan. Pelajari 4 langkah cek fakta gizi.',
      category: 'Panduan Label',
      icon: Icons.qr_code_scanner_rounded,
      readTime: '5 mnt baca',
      sections: [
        ArticleSection(
          heading: '1. Cek Takaran Saji (Serving Size)',
          body: 'Angka gizi yang tertera di label belakang adalah untuk SATU SAJIAN, bukan satu bungkus utuh! Jika 1 kemasan botol berisi 2.5 sajian dan Anda menghabiskannya sekaligus, maka kalikan total gula dan kalori dengan 2.5.',
        ),
        ArticleSection(
          heading: '2. Cek Total Gula (Sugars)',
          body: 'Lihat baris "Gula / Total Sugars". Produk dikategorikan rendah gula jika kandungan gulanya kurang dari 5 gram per 100 gram produk padat (atau < 2.5g per 100ml cairan).',
        ),
        ArticleSection(
          heading: '3. Waspadai Nama Tersembunyi Gula dalam Komposisi',
          body: 'Produsen sering menyembunyikan gula dengan nama ilmiah di daftar bahan (Ingredients). Waspadai nama-nama ini: Sukrosa, Fruktosa, Glukosa, Sirup Jagung (HFCS), Maltodekstrin, Dekstrosa, Molase, dan Konsentrat Jus Buah.',
        ),
        ArticleSection(
          heading: '4. Perhatikan Urutan Bahan',
          body: 'Daftar bahan ditulis berdasarkan urutan persentase terbanyak. Jika gula/sirup berada di 3 urutan pertama, artinya produk tersebut didominasi oleh gula.',
          tipNote: 'Gunakan fitur Scan AI GlukoLens untuk membaca dan menganalisis kandungan gula serta dampaknya secara instan!',
        ),
      ],
    ),
    EducationArticle(
      id: 'art_4',
      title: 'Penanganan Darurat Hipoglikemia: Aturan 15-15',
      subtitle: 'Langkah cepat pertolongan pertama saat kadar gula darah turun mendadak di bawah 70 mg/dL.',
      category: 'First Aid',
      icon: Icons.emergency_rounded,
      readTime: '3 mnt baca',
      sections: [
        ArticleSection(
          heading: '⚠️ Tanda & Gejala Hipoglikemia',
          body: 'Gula darah < 70 mg/dL ditandai dengan: Keringat dingin berlebih, gemetar hebat, jantung berdebar, pusing/layu, bingung, hingga penglihatan kabur.',
        ),
        ArticleSection(
          heading: '⚡ Protokol Aturan 15-15',
          body: '1. KONSUMSI 15 gram Karbohidrat Cepat Serap SEGERA:\n   - 1/2 gelas jus buah manis (120 ml)\n   - 1 sendok makan gula pasir dilarutkan dalam air hangat\n   - 3-4 butir permen manis biasa\n\n2. ISTIRAHAT 15 menit tanpa beraktivitas fisik.\n\n3. CEK KEMBALI kadar gula darah setelah 15 menit. Jika masih di bawah 70 mg/dL, ulangi konsumsi 15 gram karbohidrat lagi.\n\n4. Setelah stabil (>70 mg/dL), makan camilan berprotein (seperti biskuit gandum atau sepotong keju) agar gula tidak anjlok kembali.',
          tipNote: 'Penting: Jangan berikan makanan cair/permen jika penderita dalam kondisi tidak sadar sepenuhnya. Segera bawa ke IGD RS terdekat!',
        ),
      ],
    ),
    EducationArticle(
      id: 'art_5',
      title: 'Mengenali & Menangani Hiperglikemia (Gula Darah Melonjak Tinggi)',
      subtitle: 'Apa yang harus dilakukan saat kadar gula darah melampaui 200 mg/dL pasca makan.',
      category: 'First Aid',
      icon: Icons.warning_amber_rounded,
      readTime: '4 mnt baca',
      sections: [
        ArticleSection(
          heading: '⚠️ Tanda & Gejala Hiperglikemia',
          body: 'Gula darah > 200 mg/dL ditandai dengan: Sangat haus (polidipsia), sering buang air kecil (poliuria), mulut terasa sangat kering, lelah luar biasa, dan sakit kepala.',
        ),
        ArticleSection(
          heading: '💡 Langkah Mitigasi Cepat',
          body: '1. Minum Air Putih Banyak (1-2 gelas sekaligus) untuk membantu ginjal membuang kelebihan glukosa melalui urine.\n2. Lakukan Jalan Kaki Ringan 15-20 Menit: Aktivitas fisik ringan merangsang otot menyerap glukosa darah tanpa memerlukan banyak insulin.\n3. Jangan langsung rebahan / tidur setelah makan makanan tinggi karbohidrat.\n4. Cek dosis obat oral atau insulin sesuai petunjuk dokter spesialis Anda.',
          tipNote: 'Peringatan Darurat: Jika napas berbau buah manis (Ketoasidosis) atau disertai mual muntah hebat, segera hubungi dokter.',
        ),
      ],
    ),
    EducationArticle(
      id: 'art_6',
      title: 'Trik Kombinasi Makanan (Food Pairing) untuk Menstabilkan GI',
      subtitle: 'Cara pintar menikmati makanan favorit tanpa takut lonjakan gula darah mendadak.',
      category: 'Tips Sehat',
      icon: Icons.restaurant_rounded,
      readTime: '3 mnt baca',
      sections: [
        ArticleSection(
          heading: 'Prinsip "Protein & Serat sebagai Bumper Glukosa"',
          body: 'Saat Anda mengonsumsi karbohidrat (seperti nasi atau roti), kecepatan penyerapan glukosa sangat tergantung pada teman pendampingnya di piring.\n\nJika karbohidrat dimakan bersama Serat (sayuran) dan Protein/Lemak Sehat (tahu, tempe, telur, ikan), serat akan membentuk matriks gel di lambung yang memperlambat pengosongan lambung. Hasilnya: Lonjakan gula darah menjadi sangat mulus dan tidak memicu spike insulin.',
        ),
        ArticleSection(
          heading: '3 Aturan Urutan Makan (Food Sequencing)',
          body: '1. Utamakan makan SAYURAN (Serat) terlebih dahulu selama 3-5 menit pertama.\n2. Lanjutkan dengan LAUK PAUK (Protein & Lemak).\n3. Terakhir makan KARBOHIDRAT (Nasi/Ubi/Roti).\n\nRiset membuktikan urutan makan ini dapat menekan lonjakan glukosa pasca makan hingga 30-40%!',
          tipNote: 'Coba hari ini: Makan mangkuk tumis buncis Anda sebelum menyentuh nasi merah!',
        ),
      ],
    ),
    EducationArticle(
      id: 'art_7',
      title: 'Panduan Olahraga Aman untuk Penderita Diabetes',
      subtitle: 'Waktu terbaik berolahraga dan cara mencegah risiko hipoglikemia saat latihan.',
      category: 'Tips Sehat',
      icon: Icons.fitness_center_rounded,
      readTime: '4 mnt baca',
      sections: [
        ArticleSection(
          heading: 'Kapan Waktu Terbaik Berolahraga?',
          body: 'Waktu paling efektif bagi penderita diabetes untuk berolahraga adalah 30-60 menit SETELAH MAKAN UTAMA. Pada jendela waktu ini, gula darah sedang berada di puncak. Olahraga ringan akan langsung menggunakan glukosa tersebut sebagai energi latihan.',
        ),
        ArticleSection(
          heading: 'Rekomendasi Jenis Latihan',
          body: '- Jalan cepat 30 menit sehari (5x seminggu)\n- Bersepeda santai / Berenang\n- Latihan beban ringan (Resistance Training 2x seminggu) untuk meningkatkan massa otot sebagai penampung glukosa alami terbesar.',
          tipNote: 'Selalu bawa 2-3 butir permen manis di kantong saat berolahraga sebagai pertolongan pertama jika mendadak merasa pusing/lembur.',
        ),
      ],
    ),
    EducationArticle(
      id: 'art_8',
      title: 'Pengaruh Rokok & Nikotin pada Resistensi Insulin',
      subtitle: 'Mengapa perokok aktif dengan diabetes membutuhkan kontrol gula darah yang lebih ketat.',
      category: 'Tips Sehat',
      icon: Icons.smoking_rooms_rounded,
      readTime: '4 mnt baca',
      sections: [
        ArticleSection(
          heading: 'Bagaimana Nikotin Merusak Sensitivitas Insulin?',
          body: 'Nikotin dalam asap rokok merangsang pelepasan hormon kortisol dan katekolamin yang bersifat antagonis terhadap insulin. Hal ini menyebabkan sel-sel tubuh menjadi resisten (kebal) terhadap insulin sebesar 15-20% lebih tinggi dibanding non-perokok.',
        ),
        ArticleSection(
          heading: 'Panduan Khusus Diabetesi Perokok',
          body: '1. Hindari merokok 1 jam sebelum dan 1 jam sesudah makan karbohidrat.\n2. Manfaatkan fitur Quit Tapering Tracker di GlukoLens untuk mengurangi jumlah batang rokok secara bertahap.\n3. Perbanyak konsumsi antioksidan (Vitamin C dari jambu biji & brokoli) untuk menetralkan radikal bebas asap rokok.',
          tipNote: 'Setiap berkurang 5 batang rokok per hari, sensitivitas insulin tubuh Anda akan membaik secara signifikan dalam 48 jam!',
        ),
      ],
    ),
  ];

  // ── 4. GLOSARIUM KAMUS ISTILAH MEDIS & NUTRISI ──
  static const List<GlossaryItem> glossaryItems = [
    GlossaryItem(
      term: 'GI (Indeks Glikemik)',
      category: 'Konsep Dasar',
      definition: 'Skala 0-100 yang mengukur seberapa cepat bahan makanan berkarbohidrat diubah menjadi glukosa dalam aliran darah.',
      clinicalImpact: 'Makanan GI rendah (<55) mencegah lonjakan gula darah pasca makan dan meredakan beban pankreas.',
    ),
    GlossaryItem(
      term: 'GL (Glycemic Load / Beban Glikemik)',
      category: 'Konsep Dasar',
      definition: 'Ukuran gabungan antara Indeks Glikemik (GI) dengan porsi gram karbohidrat dalam satu kali makan. Rumus: (GI x Gram Karbo) / 100.',
      clinicalImpact: 'Memberikan gambaran respon gula darah yang lebih presisi berdasarkan porsi makan nyata.',
    ),
    GlossaryItem(
      term: 'BMR (Basal Metabolic Rate)',
      category: 'Metabolisme',
      definition: 'Jumlah energi kalori minimal yang dibutuhkan tubuh saat istirahat total untuk menjalankan fungsi organ vital (jantung, paru, otak).',
      clinicalImpact: 'Dihitung berdasarkan rumus PERKENI Kemenkes RI (25-30 kcal x Berat Badan Ideal).',
    ),
    GlossaryItem(
      term: 'TDEE (Total Daily Energy Expenditure)',
      category: 'Metabolisme',
      definition: 'Total kebutuhan energi kalori harian yang memperhitung BMR, tingkat aktivitas fisik, dan faktor usia/kondisi medis.',
      clinicalImpact: 'Acuan utama GlukoLens dalam menentukan batas maksimal konsumsi gula harian aman (5% dari TDEE).',
    ),
    GlossaryItem(
      term: 'HbA1c (Hemoglobin A1c)',
      category: 'Tes Medis',
      definition: 'Pemeriksaan darah laboratorium yang mengukur persentase rata-rata kadar gula darah dalam 2 sampai 3 bulan terakhir.',
      clinicalImpact: 'Target aman penderita diabetes adalah HbA1c < 7.0% (Standar ADA & PERKENI).',
    ),
    GlossaryItem(
      term: 'GDP (Gula Darah Puasa)',
      category: 'Tes Medis',
      definition: 'Kadar gula darah yang diukur setelah berpuasa minimal 8-10 jam (hanya boleh minum air putih).',
      clinicalImpact: 'Kadar normal GDP: 70-99 mg/dL. Diabetik: ≥ 126 mg/dL.',
    ),
    GlossaryItem(
      term: 'FINDRISC Score',
      category: 'Skrining Medis',
      definition: 'Finnish Diabetes Risk Score — algoritma medis standar WHO & Eropa untuk memprediksi tingkat risiko terkena Diabetes Tipe 2 dalam 10 tahun.',
      clinicalImpact: 'Memperhitungkan Usia, BMI, Lingkar Perut, Olahraga, Hipertensi, dan Riwayat Keluarga.',
    ),
    GlossaryItem(
      term: 'Sensitivitas Insulin',
      category: 'Fisiologi Medis',
      definition: 'Kemampuan sel-sel tubuh (otot, hati, lemak) untuk merespon dan menyerap glukosa darah saat dipicu oleh hormon insulin.',
      clinicalImpact: 'Semakin tinggi sensitivitas insulin, semakin stabil gula darah dan semakin sedikit beban pankreas.',
    ),
    GlossaryItem(
      term: 'Resistensi Insulin',
      category: 'Fisiologi Medis',
      definition: 'Kondisi di mana sel tubuh menjadi "kebal" / tidak merespon insulin, sehingga glukosa menumpuk tinggi di aliran darah.',
      clinicalImpact: 'Penyebab utama Diabetes Tipe 2. Dipicu oleh lemak perut, gaya hidup kurang gerak, dan rokok.',
    ),
    GlossaryItem(
      term: 'Pati Resisten (Resistant Starch)',
      category: 'Zat Gizi',
      definition: 'Jenis pati karbohidrat kompleks yang lolos dari pencernaan usus halus dan difermentasi oleh bakteri baik di usus besar.',
      clinicalImpact: 'Terbentuk saat nasi putih dimasak lalu didinginkan (4°C) semalaman. Menurunkan nilai GI nasi secara signifikan.',
    ),
    GlossaryItem(
      term: 'Beta-Glukan',
      category: 'Zat Gizi',
      definition: 'Serat larut air istimewa yang terdapat melimpah pada oatmeal dan barley.',
      clinicalImpact: 'Membentuk gel pelindung di dinding lambung yang memperlambat penyerapan gula dan kolesterol jahat.',
    ),
    GlossaryItem(
      term: 'Pektin',
      category: 'Zat Gizi',
      definition: 'Serat alami pembentuk gel yang banyak terkandung pada buah apel hijau dan jambu biji.',
      clinicalImpact: 'Memperlambat pencernaan dan memberikan rasa kenyang bertahan lama.',
    ),
  ];
}
