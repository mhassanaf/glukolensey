import '../services/findrisc_calculator.dart';

enum DiabetesType {
  none,
  type1,
  type2,
  gestational;

  String get displayName {
    switch (this) {
      case DiabetesType.none:
        return 'Belum Didiagnosis / Skrining Risiko';
      case DiabetesType.type1:
        return 'Diabetes Tipe 1';
      case DiabetesType.type2:
        return 'Diabetes Tipe 2';
      case DiabetesType.gestational:
        return 'Diabetes Gestasional (Saat Hamil)';
    }
  }

  String get description {
    switch (this) {
      case DiabetesType.none:
        return 'Menggunakan algoritma FINDRISC & rumus PERKENI untuk mengukur risiko 10 tahun ke depan.';
      case DiabetesType.type1:
        return 'Fokus GlukoLens: Peringatan hipoglikemia & takaran karbohidrat absolut.';
      case DiabetesType.type2:
        return 'Fokus GlukoLens: Pengurangan kalori, gula tambahan, dan peningkatan sensitivitas insulin.';
      case DiabetesType.gestational:
        return 'Fokus GlukoLens: Kontrol glukosa ketat selama kehamilan.';
    }
  }
}

enum ActivityLevel {
  light,    // Ringan: Duduk, kerja kantor, olahraga <1x/minggu (Faktor 1.2)
  moderate, // Sedang: Banyak jalan, olahraga 1-3x/minggu (Faktor 1.375)
  heavy;    // Berat: Olahraga 4-7x/minggu, kerja fisik berat (Faktor 1.5)

  String get displayName {
    switch (this) {
      case ActivityLevel.light:
        return '🟢 Ringan (Jarang Olahraga / Kerja Duduk)';
      case ActivityLevel.moderate:
        return '🟡 Sedang (Olahraga 1-3x/Minggu / Aktif Bergerak)';
      case ActivityLevel.heavy:
        return '🔴 Berat (Olahraga 4-7x/Minggu / Fisik Berat)';
    }
  }

  String get description {
    switch (this) {
      case ActivityLevel.light:
        return 'Sebagian besar aktivitas dilakukan dalam posisi duduk/istirahat. Faktor Aktivitas = 1.20.';
      case ActivityLevel.moderate:
        return 'Berjalan kaki aktif, berkebun, atau berolahraga sedang 1-3 kali seminggu. Faktor Aktivitas = 1.375.';
      case ActivityLevel.heavy:
        return 'Pekerjaan fisik berat, atlet, atau olahraga intensif 4-7 kali seminggu. Faktor Aktivitas = 1.50.';
    }
  }

  double get activityFactor {
    switch (this) {
      case ActivityLevel.light:
        return 1.20;
      case ActivityLevel.moderate:
        return 1.375;
      case ActivityLevel.heavy:
        return 1.50;
    }
  }
}

enum SmokingStatus {
  active,     // Perokok Aktif (Setiap Hari)
  occasional, // Perokok Kadang-kadang
  nonSmoker;  // Tidak Merokok / Sudah Berhenti

  String get displayName {
    switch (this) {
      case SmokingStatus.active:
        return 'Perokok Aktif (Setiap Hari)';
      case SmokingStatus.occasional:
        return 'Perokok Kadang-Kadang';
      case SmokingStatus.nonSmoker:
        return 'Tidak Merokok / Sudah Berhenti';
    }
  }
}

class UserProfile {
  final String id;
  final String email;
  final String name;
  final String? profileImageUrl;

  // Q1 Branching: Diagnosed Diabetes
  final bool hasDiagnosedDiabetes;
  final DiabetesType diabetesType;
  final String? gdpOrHba1cValue;
  final bool isUnknownGdp;
  final bool takesInsulinOrMedication;

  // Medical Parameters
  final int ageYears;
  final double heightCm;
  final double weightKg;
  final double waistCircumferenceCm;
  final bool isUnknownWaist;
  final bool isMale;
  final ActivityLevel activityLevel;
  final bool hasHypertensionMedication;
  final bool hasHighBloodSugarHistory;
  final String familyDiabetesHistory; // 'none', 'secondary', 'primary'
  final List<String> comorbidities; // ['hypertension', 'heart', 'kidney', 'cholesterol']

  // Smoking Parameters & Cessation Target
  final SmokingStatus smokingStatus;
  final int dailyCigarettesCount;
  final int targetCigarettesLimit;

  final DateTime createdAt;

  UserProfile({
    required this.id,
    required this.email,
    required this.name,
    this.profileImageUrl,
    required this.hasDiagnosedDiabetes,
    this.diabetesType = DiabetesType.type2,
    this.gdpOrHba1cValue,
    this.isUnknownGdp = false,
    this.takesInsulinOrMedication = false,
    this.ageYears = 30,
    this.heightCm = 168.0,
    this.weightKg = 65.0,
    double waistCircumferenceCm = 80.0,
    this.isUnknownWaist = false,
    this.isMale = true,
    this.activityLevel = ActivityLevel.moderate,
    this.hasHypertensionMedication = false,
    this.hasHighBloodSugarHistory = false,
    this.familyDiabetesHistory = 'none',
    List<String>? comorbidities,
    this.smokingStatus = SmokingStatus.nonSmoker,
    this.dailyCigarettesCount = 0,
    this.targetCigarettesLimit = 0,
    DateTime? createdAt,
  })  : comorbidities = comorbidities ?? [],
        waistCircumferenceCm = isUnknownWaist
            ? (isMale ? (heightCm * 0.52) : (heightCm * 0.49))
            : waistCircumferenceCm,
        createdAt = createdAt ?? DateTime.now();

  /// Creates a copy of this UserProfile with given fields replaced.
  UserProfile copyWith({
    String? id,
    String? email,
    String? name,
    String? profileImageUrl,
    bool? hasDiagnosedDiabetes,
    DiabetesType? diabetesType,
    String? gdpOrHba1cValue,
    bool? isUnknownGdp,
    bool? takesInsulinOrMedication,
    int? ageYears,
    double? heightCm,
    double? weightKg,
    double? waistCircumferenceCm,
    bool? isUnknownWaist,
    bool? isMale,
    ActivityLevel? activityLevel,
    bool? hasHypertensionMedication,
    bool? hasHighBloodSugarHistory,
    String? familyDiabetesHistory,
    List<String>? comorbidities,
    SmokingStatus? smokingStatus,
    int? dailyCigarettesCount,
    int? targetCigarettesLimit,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      hasDiagnosedDiabetes: hasDiagnosedDiabetes ?? this.hasDiagnosedDiabetes,
      diabetesType: diabetesType ?? this.diabetesType,
      gdpOrHba1cValue: gdpOrHba1cValue ?? this.gdpOrHba1cValue,
      isUnknownGdp: isUnknownGdp ?? this.isUnknownGdp,
      takesInsulinOrMedication:
          takesInsulinOrMedication ?? this.takesInsulinOrMedication,
      ageYears: ageYears ?? this.ageYears,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      waistCircumferenceCm: waistCircumferenceCm ?? this.waistCircumferenceCm,
      isUnknownWaist: isUnknownWaist ?? this.isUnknownWaist,
      isMale: isMale ?? this.isMale,
      activityLevel: activityLevel ?? this.activityLevel,
      hasHypertensionMedication:
          hasHypertensionMedication ?? this.hasHypertensionMedication,
      hasHighBloodSugarHistory:
          hasHighBloodSugarHistory ?? this.hasHighBloodSugarHistory,
      familyDiabetesHistory:
          familyDiabetesHistory ?? this.familyDiabetesHistory,
      comorbidities: comorbidities ?? this.comorbidities,
      smokingStatus: smokingStatus ?? this.smokingStatus,
      dailyCigarettesCount: dailyCigarettesCount ?? this.dailyCigarettesCount,
      targetCigarettesLimit:
          targetCigarettesLimit ?? this.targetCigarettesLimit,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isSmoker =>
      smokingStatus == SmokingStatus.active ||
      smokingStatus == SmokingStatus.occasional;

  bool get isPhysicallyActive => activityLevel != ActivityLevel.light;

  /// Calculate Body Mass Index (BMI = kg / m^2)
  double get bmi {
    if (heightCm <= 0) return 22.0;
    final heightMeters = heightCm / 100.0;
    return weightKg / (heightMeters * heightMeters);
  }

  /// Category label for BMI (PERKENI Asia-Pacific Guideline)
  String get bmiCategory {
    final b = bmi;
    if (b < 18.5) return 'Berat Badan Kurang (Underweight)';
    if (b < 23.0) return 'Normal / Ideal (Asia-Pacific Standard)';
    if (b < 25.0) return 'Kelebihan Berat Badan (Overweight Risk)';
    if (b < 30.0) return 'Obesitas Tingkat 1 (Resistensi Insulin Sedang)';
    return 'Obesitas Tingkat 2 (Resistensi Insulin Tinggi)';
  }

  /// ── FORMULA KEDOKTERAN VALID (PERKENI KEMENKES RI) ──
  /// 1. Ideal Body Weight (BBI PERKENI)
  /// Pria: (TB - 100) - 10% x (TB - 100)
  /// Wanita: (TB - 100) - 15% x (TB - 100)
  double get idealBodyWeightKg {
    final base = (heightCm - 100).clamp(30.0, 200.0);
    return isMale ? base * 0.90 : base * 0.85;
  }

  /// 2. Basal Metabolic Rate (BMR / Kalori Basal PERKENI)
  /// Pria: 30 kcal x BBI (kg)
  /// Wanita: 25 kcal x BBI (kg)
  double get bmrCalories {
    return isMale ? 30.0 * idealBodyWeightKg : 25.0 * idealBodyWeightKg;
  }

  /// 3. Total Daily Energy Expenditure (TDEE PERKENI & ADA)
  /// Memperhitungkan koreksi Usia, Faktor Aktivitas, & Koreksi Berat Badan
  double get tdeeCalories {
    double calories = bmrCalories;

    // Koreksi Usia PERKENI:
    // 40-59 tahun: -5%
    // 60-69 tahun: -10%
    // > 70 tahun: -20%
    if (ageYears >= 70) {
      calories *= 0.80;
    } else if (ageYears >= 60) {
      calories *= 0.90;
    } else if (ageYears >= 40) {
      calories *= 0.95;
    }

    // Faktor Aktivitas Fisik:
    calories *= activityLevel.activityFactor;

    // Koreksi Status Gizi / BMI:
    final b = bmi;
    if (b >= 25.0) {
      calories *= 0.85; // Obesitas/Overweight: kurangi 15% kalori untuk penurunan BB
    } else if (b < 18.5) {
      calories *= 1.15; // Underweight: tambah 15% kalori
    }

    return calories.clamp(1200.0, 3500.0);
  }

  /// 4. BATAS GULA HARIAN MAKSIMAL (WHO & PERKENI VALID FORMULA)
  /// Standar WHO & PERKENI: Batas gula tambahan (added sugar) maksimal 5% dari TDEE.
  /// 1 gram gula = 4 kkal.
  /// Formula: (TDEE x 0.05) / 4
  /// Pengurangan Perokok (CDC/FDA): -15% toleransi akibat nikotin merusak reseptor insulin GLUT4.
  double get effectiveSugarLimitGrams {
    // 5% dari TDEE dibagi 4 kcal/gram
    double calculatedLimit = (tdeeCalories * 0.05) / 4.0;

    // Batasan klinis tambahan berdasarkan Tipe Diabetes / Status Medis (ADA Guideline)
    if (hasDiagnosedDiabetes) {
      switch (diabetesType) {
        case DiabetesType.type1:
          calculatedLimit = calculatedLimit.clamp(12.0, 20.0);
          break;
        case DiabetesType.type2:
          calculatedLimit = calculatedLimit.clamp(15.0, 25.0);
          break;
        case DiabetesType.gestational:
          calculatedLimit = calculatedLimit.clamp(12.0, 18.0);
          break;
        case DiabetesType.none:
          calculatedLimit = calculatedLimit.clamp(18.0, 30.0);
          break;
      }
    } else {
      final risk = findriscRiskLevel;
      if (risk == FindriscRiskLevel.high || risk == FindriscRiskLevel.veryHigh) {
        calculatedLimit = calculatedLimit.clamp(15.0, 20.0);
      } else if (risk == FindriscRiskLevel.moderate) {
        calculatedLimit = calculatedLimit.clamp(18.0, 24.0);
      } else {
        calculatedLimit = calculatedLimit.clamp(20.0, 30.0);
      }
    }

    // Koreksi Nikotin untuk perokok aktif (-15%)
    return isSmoker ? calculatedLimit * 0.85 : calculatedLimit;
  }

  /// FINDRISC Risk Score Calculation
  int get findriscScore {
    if (hasDiagnosedDiabetes) return 0;
    return FindriscCalculator.calculateScore(
      age: ageYears,
      bmi: bmi,
      waistCm: waistCircumferenceCm,
      isMale: isMale,
      isPhysicallyActive: activityLevel != ActivityLevel.light,
      hasHypertensionMedication: hasHypertensionMedication,
      hasHighBloodSugarHistory: hasHighBloodSugarHistory,
      familyHistory: familyDiabetesHistory,
    );
  }

  FindriscRiskLevel get findriscRiskLevel =>
      FindriscCalculator.getRiskLevel(findriscScore);

  String get insulinSensitivityLabel {
    if (isSmoker) {
      return 'Sensitivitas Insulin Terganggu (Efek Nikotin Rokok: Toleransi Gula -15%)';
    }
    return 'Sensitivitas Insulin Optimal (Berdasarkan Rumus Medis PERKENI & WHO)';
  }

  /// Medical Source Citation Text
  String get medicalFormulaSources {
    return '''
Rujukan Medis Valid Perhitungan:
1. PERKENI (Perkumpulan Endokrinologi Indonesia) - Konsensus Pengelolaan dan Pencegahan Diabetes Melitus Tipe 2 di Indonesia (2021/2025).
2. ADA (American Diabetes Association) - Standards of Care in Diabetes (2025).
3. WHO (World Health Organization) - Guideline: Sugars Intake for Adults and Children (Batas Gula <5% Total Energi Harian).
''';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'profile_image_url': profileImageUrl,
      'has_diagnosed_diabetes': hasDiagnosedDiabetes,
      'diabetes_type': diabetesType.name,
      'gdp_or_hba1c_value': gdpOrHba1cValue,
      'is_unknown_gdp': isUnknownGdp,
      'takes_insulin_or_medication': takesInsulinOrMedication,
      'age_years': ageYears,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'waist_circumference_cm': waistCircumferenceCm,
      'is_unknown_waist': isUnknownWaist,
      'is_male': isMale,
      'activity_level': activityLevel.name,
      'has_hypertension_medication': hasHypertensionMedication,
      'has_high_blood_sugar_history': hasHighBloodSugarHistory,
      'family_diabetes_history': familyDiabetesHistory,
      'comorbidities': comorbidities,
      'smoking_status': smokingStatus.name,
      'daily_cigarettes_count': dailyCigarettesCount,
      'target_cigarettes_limit': targetCigarettesLimit,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String? ?? 'usr_001',
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? 'Pengguna',
      profileImageUrl: json['profile_image_url'] as String?,
      hasDiagnosedDiabetes: json['has_diagnosed_diabetes'] as bool? ?? false,
      diabetesType: DiabetesType.values.firstWhere(
        (e) => e.name == json['diabetes_type'],
        orElse: () => DiabetesType.type2,
      ),
      gdpOrHba1cValue: json['gdp_or_hba1c_value'] as String?,
      isUnknownGdp: json['is_unknown_gdp'] as bool? ?? false,
      takesInsulinOrMedication:
          json['takes_insulin_or_medication'] as bool? ?? false,
      ageYears: (json['age_years'] as num?)?.toInt() ?? 30,
      heightCm: (json['height_cm'] as num?)?.toDouble() ?? 168.0,
      weightKg: (json['weight_kg'] as num?)?.toDouble() ?? 65.0,
      waistCircumferenceCm:
          (json['waist_circumference_cm'] as num?)?.toDouble() ?? 80.0,
      isUnknownWaist: json['is_unknown_waist'] as bool? ?? false,
      isMale: json['is_male'] as bool? ?? true,
      activityLevel: ActivityLevel.values.firstWhere(
        (e) => e.name == json['activity_level'],
        orElse: () => ActivityLevel.moderate,
      ),
      hasHypertensionMedication:
          json['has_hypertension_medication'] as bool? ?? false,
      hasHighBloodSugarHistory:
          json['has_high_blood_sugar_history'] as bool? ?? false,
      familyDiabetesHistory:
          json['family_diabetes_history'] as String? ?? 'none',
      comorbidities: (json['comorbidities'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      smokingStatus: SmokingStatus.values.firstWhere(
        (e) => e.name == json['smoking_status'],
        orElse: () => SmokingStatus.nonSmoker,
      ),
      dailyCigarettesCount:
          (json['daily_cigarettes_count'] as num?)?.toInt() ?? 0,
      targetCigarettesLimit:
          (json['target_cigarettes_limit'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}
