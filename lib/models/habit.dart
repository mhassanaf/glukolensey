/// Habit model for GlukoLens Habit Builder feature.
class Habit {
  final String id;
  final String userId;
  final String name;
  final String icon;
  final bool isActive;
  final DateTime createdAt;

  Habit({
    required this.id,
    required this.userId,
    required this.name,
    required this.icon,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String? ?? 'Kebiasaan Baru',
      icon: json['icon'] as String? ?? '✅',
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'name': name,
        'icon': icon,
        'is_active': isActive,
      };
}

/// Check-in record for a habit on a specific date.
class HabitCheckin {
  final String id;
  final String habitId;
  final String userId;

  /// The date of the check-in (time component stripped, date-only).
  final DateTime completedDate;

  HabitCheckin({
    required this.id,
    required this.habitId,
    required this.userId,
    required this.completedDate,
  });

  factory HabitCheckin.fromJson(Map<String, dynamic> json) {
    return HabitCheckin(
      id: json['id'] as String,
      habitId: json['habit_id'] as String,
      userId: json['user_id'] as String,
      completedDate: DateTime.tryParse(json['completed_date'] ?? '') ?? DateTime.now(),
    );
  }
}
