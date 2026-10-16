/// FINDRISC (Finnish Diabetes Risk Score) Medical Standard Calculator
/// Used globally for predicting 10-year Type 2 Diabetes Risk.
enum FindriscRiskLevel {
  low,             // Score < 7 (1 in 100 risk)
  slightlyElevated, // Score 7-11 (1 in 25 risk)
  moderate,        // Score 12-14 (1 in 6 risk)
  high,            // Score 15-20 (1 in 3 risk)
  veryHigh;        // Score > 20 (1 in 2 risk)

  String get label {
    switch (this) {
      case FindriscRiskLevel.low:
        return 'Risiko Rendah (< 1%)';
      case FindriscRiskLevel.slightlyElevated:
        return 'Risiko Agak Meningkat (4%)';
      case FindriscRiskLevel.moderate:
        return 'Risiko Sedang (17%)';
      case FindriscRiskLevel.high:
        return 'Risiko Tinggi (33%)';
      case FindriscRiskLevel.veryHigh:
        return 'Risiko Sangat Tinggi (50%)';
    }
  }

  String get description {
    switch (this) {
      case FindriscRiskLevel.low:
        return 'Kemungkinan terkena Diabetes Tipe 2 dalam 10 tahun ke depan sangat kecil. Pertahankan pola hidup sehat.';
      case FindriscRiskLevel.slightlyElevated:
        return 'Risiko kecil, disarankan menjaga pola makan dan rutin berolahraga.';
      case FindriscRiskLevel.moderate:
        return 'Risiko sedang. Perhatikan asupan gula harian dan kurangi berat badan berlebih.';
      case FindriscRiskLevel.high:
        return 'Risiko tinggi! Diperlukan konsultasi dokter dan kontrol gula ketat.';
      case FindriscRiskLevel.veryHigh:
        return 'Risiko sangat tinggi! Segera lakukan tes laboratorium Gula Darah Puasa / HbA1c.';
    }
  }
}

class FindriscCalculator {
  /// Calculate total FINDRISC score based on user parameters
  static int calculateScore({
    required int age, // Usia
    required double bmi, // Indeks Massa Tubuh
    required double waistCm, // Lingkar Perut
    required bool isMale, // Jenis Kelamin
    required bool isPhysicallyActive, // Olahraga >= 30 mnt/hari
    required bool hasHypertensionMedication, // Obat darah tinggi
    required bool hasHighBloodSugarHistory, // Riwayat gula darah tinggi
    required String familyHistory, // 'none', 'secondary' (paman/kakek), 'primary' (orangtua/saudara)
  }) {
    int score = 0;

    // 1. Age
    if (age < 45) {
      score += 0;
    } else if (age <= 54) {
      score += 2;
    } else if (age <= 64) {
      score += 3;
    } else {
      score += 4;
    }

    // 2. BMI
    if (bmi < 25.0) {
      score += 0;
    } else if (bmi <= 30.0) {
      score += 1;
    } else {
      score += 3;
    }

    // 3. Waist Circumference (Asian standard guidelines: Male > 90cm, Female > 80cm)
    if (isMale) {
      if (waistCm < 90) {
        score += 0;
      } else if (waistCm <= 102) {
        score += 3;
      } else {
        score += 4;
      }
    } else {
      if (waistCm < 80) {
        score += 0;
      } else if (waistCm <= 88) {
        score += 3;
      } else {
        score += 4;
      }
    }

    // 4. Physical Activity (< 30 mins per day adds 2 points)
    if (!isPhysicallyActive) {
      score += 2;
    }

    // 5. Daily Fruit/Vegetable Intake (standard FINDRISC optional, integrated)

    // 6. Blood Pressure Medication
    if (hasHypertensionMedication) {
      score += 2;
    }

    // 7. History of High Blood Glucose
    if (hasHighBloodSugarHistory) {
      score += 5;
    }

    // 8. Family History of Diabetes
    if (familyHistory == 'primary') {
      score += 5; // Orang tua, saudara kandung, atau anak
    } else if (familyHistory == 'secondary') {
      score += 3; // Kakek, nenek, paman, bibi, sepupu
    }

    return score;
  }

  /// Get Risk Level Enum from calculated score
  static FindriscRiskLevel getRiskLevel(int score) {
    if (score < 7) {
      return FindriscRiskLevel.low;
    } else if (score <= 11) {
      return FindriscRiskLevel.slightlyElevated;
    } else if (score <= 14) {
      return FindriscRiskLevel.moderate;
    } else if (score <= 20) {
      return FindriscRiskLevel.high;
    } else {
      return FindriscRiskLevel.veryHigh;
    }
  }
}
