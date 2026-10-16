import 'dart:typed_data';

enum SugarWarningLevel {
  safe,
  caution,
  danger,
}

enum MealCategory {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner'),
  snacks('Snack / Other');

  final String displayName;
  const MealCategory(this.displayName);
}

class FoodItemComponent {
  final String name;
  final String portion;
  final double sugarGrams;
  final double calories;
  final double carbsGrams;
  final double proteinGrams;

  FoodItemComponent({
    required this.name,
    required this.portion,
    required this.sugarGrams,
    required this.calories,
    required this.carbsGrams,
    required this.proteinGrams,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'portion': portion,
      'sugar_grams': sugarGrams,
      'calories': calories,
      'carbs_grams': carbsGrams,
      'protein_grams': proteinGrams,
    };
  }

  factory FoodItemComponent.fromJson(Map<String, dynamic> json) {
    return FoodItemComponent(
      name: json['name'] ?? 'Komponen Makanan',
      portion: json['portion'] ?? '1 porsi',
      sugarGrams: (json['sugar_grams'] as num?)?.toDouble() ?? 0.0,
      calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
      carbsGrams: (json['carbs_grams'] as num?)?.toDouble() ?? 0.0,
      proteinGrams: (json['protein_grams'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class MealEntry {
  final String id;
  final String foodName;
  final MealCategory category;
  final double sugarGrams;
  final double calories;
  final double carbsGrams;
  final double proteinGrams;
  final SugarWarningLevel warningLevel;
  final String mitigationAdvice;
  final String? imageAsset;
  final Uint8List? imageBytes;
  final List<FoodItemComponent> itemizedComponents;
  final DateTime timestamp;

  String get imageUrl =>
      imageAsset ??
      'https://lh3.googleusercontent.com/aida-public/AB6AXuD3IUAgEkkgUzlJG-G87jh0BUqgZuhu0NkZ62UhwW1banpg-7jah_Eel-_nRIt_RLvQRf3r9dTLB8XwqN4evMwNYnFCyPquNEPY9lKxOAN7zcFzBXDgoEPRuVdP2wqQdTqoTtcfOOWBnqA7mn-9dhLlOVX-DrYhTqcYyCtImh8pQk4bv0DsZS3UA38vf9dBGIyR2MfCxjZqqyLdwiO3ZQKYd2JeH4SfH0-GQsjAt7bTZ_hbv_6Rx-C8mL3r2JWywpOcI4sSucLTm70z';

  MealEntry({
    required this.id,
    required this.foodName,
    required this.category,
    required this.sugarGrams,
    required this.calories,
    required this.carbsGrams,
    this.proteinGrams = 15.0,
    required this.warningLevel,
    required this.mitigationAdvice,
    this.imageAsset,
    this.imageBytes,
    this.itemizedComponents = const [],
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'food_name': foodName,
      'category': category.name,
      'sugar_grams': sugarGrams,
      'calories': calories,
      'carbs_grams': carbsGrams,
      'protein_grams': proteinGrams,
      'warning_level': warningLevel.name,
      'mitigation_advice': mitigationAdvice,
      'image_asset': imageAsset,
      'itemized_components': itemizedComponents.map((e) => e.toJson()).toList(),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory MealEntry.fromJson(Map<String, dynamic> json) {
    var rawComponents = json['itemized_components'] as List?;
    List<FoodItemComponent> components = rawComponents != null
        ? rawComponents.map((e) => FoodItemComponent.fromJson(e)).toList()
        : [];

    return MealEntry(
      id: json['id'] ?? '',
      foodName: json['food_name'] ?? 'Makanan',
      category: MealCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => MealCategory.snacks,
      ),
      sugarGrams: (json['sugar_grams'] as num?)?.toDouble() ?? 0.0,
      calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
      carbsGrams: (json['carbs_grams'] as num?)?.toDouble() ?? 0.0,
      proteinGrams: (json['protein_grams'] as num?)?.toDouble() ?? 15.0,
      warningLevel: SugarWarningLevel.values.firstWhere(
        (e) => e.name == json['warning_level'],
        orElse: () => SugarWarningLevel.safe,
      ),
      mitigationAdvice: json['mitigation_advice'] ?? '',
      imageAsset: json['image_asset'],
      itemizedComponents: components,
      timestamp: json['timestamp'] != null ? DateTime.tryParse(json['timestamp']) : null,
    );
  }
}
