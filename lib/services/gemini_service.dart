import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/meal_entry.dart';
import '../models/user_profile.dart';

class GeminiAIService {
  // Official Google AI Studio API Key
  static String apiKey = 'AQ.Ab8RN6KiNwd5gAz2mjPwWGxL4kmwNQlShkLlAJpqQm3qhXcudQ';

  // Candidate model names (verified active on Google AI Studio)
  static const List<String> _candidateModels = [
    'gemini-3.6-flash',
    'gemini-3.5-flash',
    'gemini-flash-latest',
    'gemini-2.0-flash-lite',
    'gemini-2.0-flash',
  ];

  /// Result wrapper class for food analysis with error handling
  static Future<AnalysisResult> analyzeFoodImageResult({
    required Uint8List imageBytes,
    required MealCategory category,
    UserProfile? userProfile,
  }) async {
    final isSmoker = userProfile?.isSmoker ?? false;

    final promptText = '''
Anda adalah GlukoLens AI — ahli gizi klinis dan AI medis pemantau gula darah penderita diabetes.
Tugas pertama dan terpenting Anda:
DETERMINASI: Apakah foto ini memperlihatkan MAKANAN atau MINUMAN yang bisa dikonsumsi?
- Jika foto memperlihatkan objek NON-MAKANAN (misal: wajah, sepatu, meja, dokumen, pemandangan, hewan, baju, dll), kembalikan JSON dengan "is_food": false.
- Jika foto memperlihatkan MAKANAN / MINUMAN, kembalikan "is_food": true dan analisis nutrisinya berdasarkan TKPI Kemenkes RI & USDA.

ATURAN KHUSUS PRODUK KEMASAN & TABEL INFORMASI NILAI GIZI (BPOM INDONESIA):
1. Jika foto memperlihatkan PRODUK KEMASAN / BUNGKUSAN (seperti Happytos Tortilla Chips, Chitato, Indomie, Ultra Milk, Biskuit Roma, dll) atau TABEL INFORMASI NILAI GIZI (Nutrition Facts), Anda WAJIB memuat dan mengekstrak angka nutrisi PERSIS dari tabel nilai gizi BPOM resmi produk tersebut.
2. PERHATIKAN "TAKARAN SAJI" (Serving Size): Hitung nutrisi per 1 Takaran Saji standar kemasan (misal Happytos per 25g/sajian: Kalori ±130-140 kcal, Karbohidrat ±16g, Protein ±2g, Gula ±0-1g), BUKAN untuk seluruh isi kantong 160g.
3. Utamakan akurasi angka Gula (sugar_grams), Kalori (calories), Karbohidrat (carbs_grams), dan Protein (protein_grams) agar 100% sama dengan label informasi gizi kemasan BPOM.

Format JSON murni yang WAJIB dikembalikan (tanpa markdown/kode blok):
{
  "is_food": true,
  "error_message": null,
  "food_name": "Nama Makanan/Minuman Spesifik",
  "sugar_grams": 4.5,
  "calories": 480.0,
  "carbs_grams": 58.0,
  "protein_grams": 21.0,
  "warning_level": "safe",
  "mitigation_advice": "Saran mitigasi gula darah dan aktivitas fisik spesifik",
  "itemized_components": [
    {
      "name": "Nasi Putih",
      "portion": "1 centong (150g)",
      "sugar_grams": 0.1,
      "calories": 200.0,
      "carbs_grams": 44.0,
      "protein_grams": 4.0
    }
  ]
}

Aturan warning_level:
- "safe": Total gula < 5 gram
- "caution": Total gula 5-15 gram
- "danger": Total gula > 15 gram

Jika "is_food": false, kembalikan format ini:
{
  "is_food": false,
  "error_message": "Objek dalam foto tidak terdeteksi sebagai makanan atau minuman. Silakan jepret ulang foto makanan Anda.",
  "food_name": "Bukan Makanan/Minuman",
  "sugar_grams": 0.0,
  "calories": 0.0,
  "carbs_grams": 0.0,
  "protein_grams": 0.0,
  "warning_level": "safe",
  "mitigation_advice": "",
  "itemized_components": []
}
''';

    String? responseText;
    String? lastError;

    if (apiKey.isNotEmpty && apiKey != 'PASTE_GEMINI_API_KEY_ANDA_DI_SINI') {
      final base64Image = base64Encode(imageBytes);
      final requestBody = jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': promptText},
              {
                'inline_data': {
                  'mime_type': 'image/jpeg',
                  'data': base64Image,
                }
              }
            ]
          }
        ],
        'generationConfig': {
          'response_mime_type': 'application/json',
        }
      });

      for (final modelName in _candidateModels) {
        try {
          final url = Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$apiKey',
          );

          final response = await http.post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: requestBody,
          ).timeout(const Duration(seconds: 30));

          if (response.statusCode == 200) {
            final jsonResp = jsonDecode(response.body);
            final candidates = jsonResp['candidates'] as List?;
            if (candidates != null && candidates.isNotEmpty) {
              final parts = candidates[0]['content']['parts'] as List?;
              if (parts != null && parts.isNotEmpty) {
                final text = parts[0]['text'] as String?;
                if (text != null && text.isNotEmpty) {
                  responseText = text;
                  break;
                }
              }
            }
          } else {
            lastError = 'HTTP ${response.statusCode}: ${response.body}';
          }
        } catch (e) {
          lastError = e.toString();
          continue;
        }
      }
    }

    if (responseText == null || responseText.isEmpty) {
      return AnalysisResult.failure(
        errorMessage: 'Koneksi ke Gemini AI tidak tersedia ($lastError). Silakan periksa jaringan internet Anda.',
      );
    }

    try {
      String cleanJson = responseText.trim();
      if (cleanJson.contains('```')) {
        final start = cleanJson.indexOf('{');
        final end = cleanJson.lastIndexOf('}');
        if (start != -1 && end != -1) {
          cleanJson = cleanJson.substring(start, end + 1);
        }
      }

      final Map<String, dynamic> data = jsonDecode(cleanJson);
      final bool isFood = data['is_food'] as bool? ?? true;

      if (!isFood) {
        final err = data['error_message'] as String? ??
            'Objek dalam foto tidak terdeteksi sebagai makanan/minuman.';
        return AnalysisResult.failure(errorMessage: err);
      }

      SugarWarningLevel level = SugarWarningLevel.safe;
      final rawLevel = (data['warning_level'] as String?)?.toLowerCase();
      if (rawLevel == 'danger') {
        level = SugarWarningLevel.danger;
      } else if (rawLevel == 'caution') {
        level = SugarWarningLevel.caution;
      }

      String advice = data['mitigation_advice'] as String? ??
          'Jaga pola makan seimbang dan sempatkan 15 menit beraktivitas ringan.';
      if (isSmoker && level != SugarWarningLevel.safe) {
        advice = '[Peringatan Nikotin: Sensitivitas Insulin Terganggu] $advice';
      }

      final rawComponents = data['itemized_components'] as List?;
      final components = rawComponents
              ?.map((e) => FoodItemComponent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];

      final entry = MealEntry(
        id: 'meal_${DateTime.now().millisecondsSinceEpoch}',
        foodName: data['food_name'] as String? ?? 'Hasil Analisis GlukoLens AI',
        category: category,
        sugarGrams: (data['sugar_grams'] as num?)?.toDouble() ?? 0.0,
        calories: (data['calories'] as num?)?.toDouble() ?? 0.0,
        carbsGrams: (data['carbs_grams'] as num?)?.toDouble() ?? 0.0,
        proteinGrams: (data['protein_grams'] as num?)?.toDouble() ?? 0.0,
        warningLevel: level,
        mitigationAdvice: advice,
        imageBytes: imageBytes,
        itemizedComponents: components,
      );

      return AnalysisResult.success(mealEntry: entry);
    } catch (e) {
      return AnalysisResult.failure(
        errorMessage: 'Gagal memproses struktur data dari AI. Silakan ambil foto ulang.',
      );
    }
  }

  /// Backward-compatible wrapper
  static Future<MealEntry> analyzeFoodImage({
    required Uint8List imageBytes,
    required MealCategory category,
    UserProfile? userProfile,
  }) async {
    final result = await analyzeFoodImageResult(
      imageBytes: imageBytes,
      category: category,
      userProfile: userProfile,
    );

    if (result.isSuccess && result.mealEntry != null) {
      return result.mealEntry!;
    }

    throw Exception(result.errorMessage ?? 'Gagal menganalisis makanan.');
  }
}

class AnalysisResult {
  final bool isSuccess;
  final String? errorMessage;
  final MealEntry? mealEntry;

  AnalysisResult.success({required this.mealEntry})
      : isSuccess = true,
        errorMessage = null;

  AnalysisResult.failure({required this.errorMessage})
      : isSuccess = false,
        mealEntry = null;
}
