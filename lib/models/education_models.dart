import 'package:flutter/material.dart';

enum GICategory {
  low,
  medium,
  high,
}

extension GICategoryExtension on GICategory {
  String get displayName {
    switch (this) {
      case GICategory.low:
        return 'GI Rendah (<55)';
      case GICategory.medium:
        return 'GI Sedang (56-69)';
      case GICategory.high:
        return 'GI Tinggi (>70)';
    }
  }

  Color get color {
    switch (this) {
      case GICategory.low:
        return const Color(0xFF5A6237); // Sage Green Safe
      case GICategory.medium:
        return const Color(0xFF8A7650); // Amber Caution
      case GICategory.high:
        return const Color(0xFF4B2E2B); // Dark Walnut Danger
    }
  }

  Color get backgroundColor {
    switch (this) {
      case GICategory.low:
        return const Color(0xFFDEE8B1);
      case GICategory.medium:
        return const Color(0xFFF9DFB2);
      case GICategory.high:
        return const Color(0xFFFFDAD6);
    }
  }
}

class RecipeItem {
  final String id;
  final String title;
  final String description;
  final String category; // 'Sarapan', 'Makan Siang', 'Makan Malam', 'Cemilan'
  final int giValue;
  final GICategory giCategory;
  final double calories;
  final double carbsGrams;
  final double proteinGrams;
  final double fiberGrams;
  final int prepTimeMinutes;
  final List<String> ingredients;
  final List<String> instructions;
  final IconData icon;
  final List<String> tags;

  const RecipeItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.giValue,
    required this.giCategory,
    required this.calories,
    required this.carbsGrams,
    required this.proteinGrams,
    required this.fiberGrams,
    required this.prepTimeMinutes,
    required this.ingredients,
    required this.instructions,
    required this.icon,
    required this.tags,
  });
}

class GIItem {
  final String id;
  final String name;
  final String category; // 'Beras & Serealia', 'Umbi-umbian', 'Buah-buahan', 'Sayuran', 'Protein', 'Gula & Pemanis'
  final int giValue;
  final GICategory giCategory;
  final double calories;
  final double carbsGrams;
  final double fiberGrams;
  final double proteinGrams;
  final String portionNote;

  const GIItem({
    required this.id,
    required this.name,
    required this.category,
    required this.giValue,
    required this.giCategory,
    required this.calories,
    required this.carbsGrams,
    required this.fiberGrams,
    required this.proteinGrams,
    required this.portionNote,
  });
}

class EducationArticle {
  final String id;
  final String title;
  final String subtitle;
  final String category; // 'Apa itu GI?', 'Mitos vs Fakta', 'Panduan Label', 'First Aid', 'Tips Sehat'
  final IconData icon;
  final String readTime;
  final List<ArticleSection> sections;

  const EducationArticle({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.readTime,
    required this.sections,
  });
}

class ArticleSection {
  final String heading;
  final String body;
  final String? tipNote;

  const ArticleSection({
    required this.heading,
    required this.body,
    this.tipNote,
  });
}

class GlossaryItem {
  final String term;
  final String category;
  final String definition;
  final String clinicalImpact;

  const GlossaryItem({
    required this.term,
    required this.category,
    required this.definition,
    required this.clinicalImpact,
  });
}
