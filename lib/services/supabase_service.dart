import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/habit.dart';
import '../models/meal_entry.dart';
import '../models/user_profile.dart';

class SupabaseService {
  static Future<void> initialize({
    String url = 'https://YOUR_SUPABASE_PROJECT.supabase.co',
    String anonKey = 'YOUR_SUPABASE_ANON_KEY',
  }) async {
    try {
      await Supabase.initialize(
        url: url,
        // ignore: deprecated_member_use
        anonKey: anonKey,
      );
    } catch (_) {}
  }

  static SupabaseClient get _client => Supabase.instance.client;

  static User? get currentUser => _client.auth.currentUser;

  /// Stream of Auth State Changes (e.g. Google OAuth redirect complete)
  static Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  /// Check if current user's email is confirmed/verified via Gmail link
  static bool get isEmailVerified {
    final user = currentUser;
    if (user == null) return false;
    return user.emailConfirmedAt != null;
  }

  /// Validate Email Format strictly (Regex)
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  /// Validate Password Strength
  static String? validatePassword(String password) {
    if (password.length < 6) {
      return 'Kata sandi minimal 6 karakter demi keamanan akun.';
    }
    return null;
  }

  /// Sign Up with Email & Password (Triggers Gmail Confirmation link)
  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      emailRedirectTo: kIsWeb ? null : 'io.supabase.glukolens://login-callback',
    );
  }

  /// Sign In with Email & Password
  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign In with Google OAuth
  static Future<bool> signInWithGoogle() async {
    return await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? null : 'io.supabase.glukolens://login-callback',
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
  }

  /// Sign Out
  static Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Change User Password
  static Future<UserResponse> changePassword(String newPassword) async {
    return await _client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  /// Save / Update User Profile to Supabase
  static Future<void> saveUserProfile(UserProfile profile) async {
    try {
      final user = currentUser;
      if (user == null) return;

      // 1. Update Auth User Metadata so profile status persists directly in user JWT
      try {
        await _client.auth.updateUser(
          UserAttributes(
            data: {'has_completed_profiling': true},
          ),
        );
      } catch (_) {}

      // 2. Upsert full medical profile into 'profiles' database table
      final data = {
        'id': user.id,
        'email': profile.email,
        'name': profile.name,
        'profile_image_url': profile.profileImageUrl,
        'has_diagnosed_diabetes': profile.hasDiagnosedDiabetes,
        'diabetes_type': profile.diabetesType.name,
        'gdp_or_hba1c_value': profile.gdpOrHba1cValue,
        'is_unknown_gdp': profile.isUnknownGdp,
        'takes_insulin_or_medication': profile.takesInsulinOrMedication,
        'age_years': profile.ageYears,
        'height_cm': profile.heightCm,
        'weight_kg': profile.weightKg,
        'waist_cm': profile.waistCircumferenceCm,
        'is_male': profile.isMale,
        'activity_level': profile.activityLevel.name,
        'is_physically_active': profile.isPhysicallyActive,
        'has_hypertension_medication': profile.hasHypertensionMedication,
        'has_high_blood_sugar_history': profile.hasHighBloodSugarHistory,
        'family_diabetes_history': profile.familyDiabetesHistory,
        'smoking_status': profile.smokingStatus.name,
        'daily_cigarettes_count': profile.dailyCigarettesCount,
        'target_cigarettes_limit': profile.targetCigarettesLimit,
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _client.from('profiles').upsert(data);
    } catch (e) {
      // Safely handle error without breaking main thread
    }
  }

  /// Fetch User Profile from Supabase
  static Future<UserProfile?> fetchUserProfile() async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final data = await _client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) return null;

      return UserProfile(
        id: data['id'],
        email: data['email'] ?? user.email ?? '',
        name: data['name'] ?? 'Pengguna',
        profileImageUrl: data['profile_image_url']?.toString(),
        hasDiagnosedDiabetes: data['has_diagnosed_diabetes'] ?? false,
        diabetesType: DiabetesType.values.firstWhere(
          (e) => e.name == data['diabetes_type'],
          orElse: () => DiabetesType.none,
        ),
        gdpOrHba1cValue: data['gdp_or_hba1c_value']?.toString(),
        isUnknownGdp: data['is_unknown_gdp'] ?? false,
        takesInsulinOrMedication: data['takes_insulin_or_medication'] ?? false,
        ageYears: (data['age_years'] as num?)?.toInt() ?? 30,
        heightCm: (data['height_cm'] as num?)?.toDouble() ?? 165.0,
        weightKg: (data['weight_kg'] as num?)?.toDouble() ?? 65.0,
        waistCircumferenceCm: (data['waist_cm'] as num?)?.toDouble() ?? 80.0,
        isMale: data['is_male'] ?? true,
        activityLevel: ActivityLevel.values.firstWhere(
          (e) => e.name == data['activity_level'],
          orElse: () => (data['is_physically_active'] == true)
              ? ActivityLevel.moderate
              : ActivityLevel.light,
        ),
        hasHypertensionMedication: data['has_hypertension_medication'] ?? false,
        hasHighBloodSugarHistory: data['has_high_blood_sugar_history'] ?? false,
        familyDiabetesHistory: data['family_diabetes_history']?.toString() ?? 'none',
        smokingStatus: SmokingStatus.values.firstWhere(
          (e) => e.name == data['smoking_status'],
          orElse: () => SmokingStatus.nonSmoker,
        ),
        dailyCigarettesCount: (data['daily_cigarettes_count'] as num?)?.toInt() ?? 0,
        targetCigarettesLimit: (data['target_cigarettes_limit'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return null;
    }
  }

  /// Upload Profile Image to Supabase Storage Bucket ('profile_images')
  static Future<String?> uploadProfileImage(Uint8List imageBytes) async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final fileName = '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await _client.storage.from('profile_images').uploadBinary(
            fileName,
            imageBytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
          );

      return _client.storage.from('profile_images').getPublicUrl(fileName);
    } catch (_) {
      return null;
    }
  }

  /// Upload Captured Food Photo to Supabase Storage Bucket ('food_images')
  static Future<String?> uploadFoodImage(Uint8List imageBytes) async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final fileName = '${user.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';

      await _client.storage.from('food_images').uploadBinary(
            fileName,
            imageBytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
          );

      return _client.storage.from('food_images').getPublicUrl(fileName);
    } catch (_) {
      return null;
    }
  }

  /// Save Meal Entry to Supabase Database ('meal_entries')
  static Future<void> saveMealEntry(MealEntry meal, Uint8List? imageBytes) async {
    try {
      final user = currentUser;
      if (user == null) return;

      String? publicImageUrl;
      if (imageBytes != null) {
        publicImageUrl = await uploadFoodImage(imageBytes);
      }

      final data = {
        'user_id': user.id,
        'food_name': meal.foodName,
        'category': meal.category.name,
        'sugar_grams': meal.sugarGrams,
        'calories': meal.calories,
        'carbs_grams': meal.carbsGrams,
        'protein_grams': meal.proteinGrams,
        'warning_level': meal.warningLevel.name,
        'mitigation_advice': meal.mitigationAdvice,
        'image_url': publicImageUrl ?? meal.imageUrl,
        'itemized_components': meal.itemizedComponents.map((e) => e.toJson()).toList(),
        'created_at': meal.timestamp.toIso8601String(),
      };

      await _client.from('meal_entries').insert(data);
    } catch (_) {}
  }

  /// Fetch User's Logged Meal History from Supabase
  static Future<List<MealEntry>> fetchUserMealHistory() async {
    try {
      final user = currentUser;
      if (user == null) return [];

      final response = await _client
          .from('meal_entries')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final List data = response as List;
      return data.map((json) {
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
          imageAsset: json['image_url'],
          itemizedComponents: components,
          timestamp: DateTime.tryParse(json['created_at'] ?? ''),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  // ──────────────────────────────────────────────────────────
  // HABIT BUILDER — CRUD Methods
  // ──────────────────────────────────────────────────────────

  /// Fetch active habits for the current user
  static Future<List<Habit>> fetchHabits() async {
    try {
      final user = currentUser;
      if (user == null) return [];

      final response = await _client
          .from('habits')
          .select()
          .eq('user_id', user.id)
          .eq('is_active', true)
          .order('created_at', ascending: true);

      final List data = response as List;
      return data.map((json) => Habit.fromJson(json)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Fetch archived (inactive) habits for the current user
  static Future<List<Habit>> fetchArchivedHabits() async {
    try {
      final user = currentUser;
      if (user == null) return [];

      final response = await _client
          .from('habits')
          .select()
          .eq('user_id', user.id)
          .eq('is_active', false)
          .order('created_at', ascending: true);

      final List data = response as List;
      return data.map((json) => Habit.fromJson(json)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Create a new habit for the current user
  static Future<Habit?> createHabit(String name, String icon) async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final response = await _client.from('habits').insert({
        'user_id': user.id,
        'name': name,
        'icon': icon,
        'is_active': true,
      }).select().single();

      return Habit.fromJson(response);
    } catch (_) {
      return null;
    }
  }

  /// Archive a habit (soft delete — sets is_active=false, preserves check-in history)
  static Future<void> archiveHabit(String habitId) async {
    try {
      await _client.from('habits').update({'is_active': false}).eq('id', habitId);
    } catch (_) {}
  }

  /// Restore an archived habit (sets is_active=true)
  static Future<void> restoreHabit(String habitId) async {
    try {
      await _client.from('habits').update({'is_active': true}).eq('id', habitId);
    } catch (_) {}
  }

  /// Check-in a habit for today (upsert to prevent duplicates)
  static Future<HabitCheckin?> checkinHabit(String habitId) async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final response = await _client.from('habit_checkins').upsert(
        {
          'habit_id': habitId,
          'user_id': user.id,
          'completed_date': todayStr,
        },
        onConflict: 'habit_id,completed_date',
      ).select().single();

      return HabitCheckin.fromJson(response);
    } catch (_) {
      return null;
    }
  }

  /// Fetch all check-in records for a specific habit, sorted DESC by date
  static Future<List<HabitCheckin>> fetchHabitCheckins(String habitId) async {
    try {
      final user = currentUser;
      if (user == null) return [];

      final response = await _client
          .from('habit_checkins')
          .select()
          .eq('habit_id', habitId)
          .eq('user_id', user.id)
          .order('completed_date', ascending: false);

      final List data = response as List;
      return data.map((json) => HabitCheckin.fromJson(json)).toList();
    } catch (_) {
      return [];
    }
  }
}

