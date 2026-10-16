import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../models/user_profile.dart';
import '../models/meal_entry.dart';
import '../services/supabase_service.dart';

class AppState extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _hasCompletedProfiling = false;
  bool _hasCompletedOnboarding = false;
  bool _isLoadingProfile = false;

  int _currentTab = 0; // 0: Dashboard, 1: Reports, 2: AI Scanner, 3: Education, 4: Profile

  UserProfile? _userProfile;
  final List<MealEntry> _mealEntries = [];

  // Smoking Tracker State for Active/Occasional Smokers
  int _smokedCigarettesToday = 0;

  // Habit Builder State
  List<Habit> _habits = [];
  final Map<String, List<HabitCheckin>> _habitCheckins = {};

  AppState() {
    _initSupabaseAuthSync();
  }

  /// Initialize Supabase Auth State Listener & Sync Existing Session
  void _initSupabaseAuthSync() {
    final user = SupabaseService.currentUser;
    if (user != null) {
      _isLoggedIn = true;
      _isLoadingProfile = true;

      // Check metadata flag immediately
      final meta = user.userMetadata;
      if (meta != null && meta['has_completed_profiling'] == true) {
        _hasCompletedProfiling = true;
        _hasCompletedOnboarding = true;
      }

      _userProfile ??= UserProfile(
        id: user.id,
        email: user.email ?? '',
        name: user.userMetadata?['full_name'] ??
            (user.email?.contains('@') == true ? user.email!.split('@')[0] : 'Pengguna'),
        hasDiagnosedDiabetes: false,
        diabetesType: DiabetesType.none,
        smokingStatus: SmokingStatus.nonSmoker,
      );
      _fetchUserDataFromSupabase();
    } else {
      _isLoggedIn = false;
      _isLoadingProfile = false;
      _userProfile = null;
    }

    try {
      SupabaseService.onAuthStateChange.listen((data) {
        final session = data.session;
        if (session != null && SupabaseService.currentUser != null) {
          _isLoggedIn = true;
          _isLoadingProfile = true;

          final sUser = session.user;
          final meta = sUser.userMetadata;
          if (meta != null && meta['has_completed_profiling'] == true) {
            _hasCompletedProfiling = true;
            _hasCompletedOnboarding = true;
          }

          _userProfile ??= UserProfile(
            id: sUser.id,
            email: sUser.email ?? '',
            name: sUser.userMetadata?['full_name'] ??
                (sUser.email?.contains('@') == true ? sUser.email!.split('@')[0] : 'Pengguna'),
            hasDiagnosedDiabetes: false,
            diabetesType: DiabetesType.none,
            smokingStatus: SmokingStatus.nonSmoker,
          );
          _fetchUserDataFromSupabase();
        } else {
          _isLoggedIn = false;
          _hasCompletedProfiling = false;
          _hasCompletedOnboarding = false;
          _isLoadingProfile = false;
          _userProfile = null;
          _mealEntries.clear();
          _habits.clear();
          _habitCheckins.clear();
        }
        notifyListeners();
      });
    } catch (_) {}
  }

  /// Fetch User Meal History & Saved Profile from Supabase Database
  Future<void> _fetchUserDataFromSupabase() async {
    final user = SupabaseService.currentUser;
    final meta = user?.userMetadata;
    final bool hasMetaFlag = meta != null && meta['has_completed_profiling'] == true;

    try {
      final remoteProfile = await SupabaseService.fetchUserProfile();
      if (remoteProfile != null) {
        _userProfile = remoteProfile;
        _hasCompletedProfiling = true;
        _hasCompletedOnboarding = true;
      } else if (hasMetaFlag) {
        _hasCompletedProfiling = true;
        _hasCompletedOnboarding = true;
      } else {
        // Require profiling only if no remote profile AND no completed metadata flag
        _hasCompletedProfiling = false;
        _hasCompletedOnboarding = false;
      }

      final remoteMeals = await SupabaseService.fetchUserMealHistory();
      if (remoteMeals.isNotEmpty) {
        _mealEntries.clear();
        _mealEntries.addAll(remoteMeals);
      }

      // Load habits & their check-ins
      await _loadHabitsFromSupabase();

      _isLoadingProfile = false;
      notifyListeners();
    } catch (_) {
      if (hasMetaFlag || _userProfile != null) {
        _hasCompletedProfiling = true;
        _hasCompletedOnboarding = true;
      }
      _isLoadingProfile = false;
      notifyListeners();
    }
  }

  // Getters (Strict Security: Require active Supabase user session)
  bool get isLoggedIn => _isLoggedIn && SupabaseService.currentUser != null;
  bool get hasCompletedProfiling => _hasCompletedProfiling;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get isLoadingProfile => _isLoadingProfile;
  int get currentTab => _currentTab;
  UserProfile? get userProfile => _userProfile;
  List<MealEntry> get mealEntries => List.unmodifiable(_mealEntries);

  int get smokedCigarettesToday => _smokedCigarettesToday;

  /// Helper to check if two dates are on the same calendar day
  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Meal entries logged for today only
  List<MealEntry> get todayMealEntries {
    final now = DateTime.now();
    return _mealEntries.where((e) => _isSameDay(e.timestamp, now)).toList();
  }

  double get totalSugarToday => todayMealEntries.fold(0.0, (sum, item) => sum + item.sugarGrams);
  double get totalCaloriesToday => todayMealEntries.fold(0.0, (sum, item) => sum + item.calories);

  double get sugarLimitGrams => _userProfile?.effectiveSugarLimitGrams ?? 25.0;
  double get remainingSugarGrams => (sugarLimitGrams - totalSugarToday).clamp(0.0, sugarLimitGrams);

  /// 7-Day Trend Data for Reports Screen (Real Data from Supabase/State)
  List<Map<String, dynamic>> get last7DaysMealData {
    final now = DateTime.now();
    const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    
    // Generate 7 days ending today
    final List<Map<String, dynamic>> result = [];
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayName = dayNames[date.weekday - 1]; // weekday is 1-based (1=Mon, 7=Sun)
      
      final dayEntries = _mealEntries.where((e) => _isSameDay(e.timestamp, date)).toList();
      final daySugar = dayEntries.fold(0.0, (sum, item) => sum + item.sugarGrams);
      final dayCalories = dayEntries.fold(0.0, (sum, item) => sum + item.calories);
      
      result.add({
        'day': dayName,
        'date': date,
        'sugar': daySugar,
        'calories': dayCalories,
        'isToday': i == 0,
        'hasData': dayEntries.isNotEmpty,
      });
    }
    return result;
  }

  // Habit Builder Getters
  List<Habit> get habits => List.unmodifiable(_habits);
  Map<String, List<HabitCheckin>> get habitCheckins => Map.unmodifiable(_habitCheckins);

  // Authentication & Profile Methods (Strict Guard: Requires active Supabase user session)
  void loginUser(String email, String password) {
    final user = SupabaseService.currentUser;
    if (user == null) {
      _isLoggedIn = false;
      _isLoadingProfile = false;
      notifyListeners();
      return;
    }

    _isLoggedIn = true;
    _isLoadingProfile = true;
    _userProfile = UserProfile(
      id: user.id,
      email: user.email ?? email,
      name: (user.email ?? email).contains('@') ? (user.email ?? email).split('@')[0] : email,
      hasDiagnosedDiabetes: false,
      diabetesType: DiabetesType.none,
      smokingStatus: SmokingStatus.nonSmoker,
    );
    _fetchUserDataFromSupabase();
    notifyListeners();
  }

  /// Logout user: sign out from Supabase and reset all state
  Future<void> logout() async {
    try {
      await SupabaseService.signOut();
    } catch (_) {}
    _isLoggedIn = false;
    _hasCompletedProfiling = false;
    _hasCompletedOnboarding = false;
    _isLoadingProfile = false;
    _currentTab = 0;
    _userProfile = null;
    _mealEntries.clear();
    _smokedCigarettesToday = 0;
    _habits.clear();
    _habitCheckins.clear();
    notifyListeners();
  }

  void saveFullMedicalProfile(UserProfile profile) {
    _userProfile = profile;
    _smokedCigarettesToday = 0; // Reset daily cigarette log
    _hasCompletedProfiling = true;
    _hasCompletedOnboarding = true;

    // Persist profile to Supabase database
    SupabaseService.saveUserProfile(profile);
    notifyListeners();
  }

  /// Update display name and persist to Supabase
  void updateDisplayName(String name) {
    if (_userProfile == null) return;
    _userProfile = _userProfile!.copyWith(name: name);
    SupabaseService.saveUserProfile(_userProfile!);
    notifyListeners();
  }

  /// Update body stats (weight, height, waist, activity) and persist to Supabase
  void updateBodyStats({
    required double weightKg,
    required double heightCm,
    required double waistCircumferenceCm,
    required ActivityLevel activityLevel,
  }) {
    if (_userProfile == null) return;
    _userProfile = _userProfile!.copyWith(
      weightKg: weightKg,
      heightCm: heightCm,
      waistCircumferenceCm: waistCircumferenceCm,
      activityLevel: activityLevel,
    );
    SupabaseService.saveUserProfile(_userProfile!);
    notifyListeners();
  }

  /// Update profile image URL and persist to Supabase
  void updateProfileImageUrl(String url) {
    if (_userProfile == null) return;
    _userProfile = _userProfile!.copyWith(profileImageUrl: url);
    SupabaseService.saveUserProfile(_userProfile!);
    notifyListeners();
  }

  void logCigaretteDelta(int delta) {
    _smokedCigarettesToday = (_smokedCigarettesToday + delta).clamp(0, 999);
    notifyListeners();
  }

  void resetCigarettesToday() {
    _smokedCigarettesToday = 0;
    notifyListeners();
  }

  void completeOnboarding() {
    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  void setTab(int index) {
    _currentTab = index;
    notifyListeners();
  }

  void addMealEntry(MealEntry entry, {Uint8List? imageBytes}) {
    _mealEntries.insert(0, entry);
    notifyListeners();

    // Persist to Supabase Database & Storage in background
    SupabaseService.saveMealEntry(entry, imageBytes ?? entry.imageBytes);
  }

  // ──────────────────────────────────────────────────────────
  // HABIT BUILDER — State Management
  // ──────────────────────────────────────────────────────────

  /// Archived habits (loaded on demand)
  List<Habit> _archivedHabits = [];
  List<Habit> get archivedHabits => List.unmodifiable(_archivedHabits);

  /// Load all active habits + their check-in histories from Supabase
  Future<void> _loadHabitsFromSupabase() async {
    try {
      final remoteHabits = await SupabaseService.fetchHabits();
      _habits = remoteHabits;
      _habitCheckins.clear();

      // Fetch check-ins for each habit in parallel
      final futures = remoteHabits.map((h) async {
        final checkins = await SupabaseService.fetchHabitCheckins(h.id);
        return MapEntry(h.id, checkins);
      });
      final results = await Future.wait(futures);
      for (final entry in results) {
        _habitCheckins[entry.key] = entry.value;
      }
    } catch (_) {}
  }

  /// Load archived habits from Supabase (called when "Kelola" UI opens)
  Future<void> loadArchivedHabits() async {
    try {
      _archivedHabits = await SupabaseService.fetchArchivedHabits();
      notifyListeners();
    } catch (_) {}
  }

  /// Add a new habit and persist to Supabase
  Future<void> addHabit(String name, String icon) async {
    final habit = await SupabaseService.createHabit(name, icon);
    if (habit != null) {
      _habits.add(habit);
      _habitCheckins[habit.id] = [];
      notifyListeners();
    }
  }

  /// Archive a habit (soft delete — data check-in tetap utuh)
  Future<void> archiveHabit(String habitId) async {
    await SupabaseService.archiveHabit(habitId);
    final habit = _habits.firstWhere((h) => h.id == habitId,
        orElse: () => Habit(id: habitId, userId: '', name: '', icon: ''));
    _habits.removeWhere((h) => h.id == habitId);
    if (habit.id == habitId && habit.name.isNotEmpty) {
      _archivedHabits.add(Habit(
        id: habit.id,
        userId: habit.userId,
        name: habit.name,
        icon: habit.icon,
        isActive: false,
        createdAt: habit.createdAt,
      ));
    }
    notifyListeners();
  }

  /// Restore an archived habit back to active
  Future<void> restoreHabit(String habitId) async {
    await SupabaseService.restoreHabit(habitId);
    final habit = _archivedHabits.firstWhere((h) => h.id == habitId,
        orElse: () => Habit(id: habitId, userId: '', name: '', icon: ''));
    _archivedHabits.removeWhere((h) => h.id == habitId);
    if (habit.id == habitId && habit.name.isNotEmpty) {
      _habits.add(Habit(
        id: habit.id,
        userId: habit.userId,
        name: habit.name,
        icon: habit.icon,
        isActive: true,
        createdAt: habit.createdAt,
      ));
      // Reload check-ins for restored habit
      final checkins = await SupabaseService.fetchHabitCheckins(habitId);
      _habitCheckins[habitId] = checkins;
    }
    notifyListeners();
  }

  /// Check-in a habit for today
  Future<void> checkinHabit(String habitId) async {
    final checkin = await SupabaseService.checkinHabit(habitId);
    if (checkin != null) {
      // Insert at the beginning (sorted DESC by date)
      _habitCheckins[habitId] = [checkin, ...(_habitCheckins[habitId] ?? [])];
      notifyListeners();
    }
  }

  /// Check if a habit has already been checked-in today
  bool isCheckedInToday(String habitId) {
    final checkins = _habitCheckins[habitId];
    if (checkins == null || checkins.isEmpty) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return checkins.any((c) {
      final d = DateTime(c.completedDate.year, c.completedDate.month, c.completedDate.day);
      return d == today;
    });
  }

  /// Calculate current streak for a habit.
  /// O(n) single-pass: counts consecutive days backward from today.
  int currentStreak(String habitId) {
    final checkins = _habitCheckins[habitId];
    if (checkins == null || checkins.isEmpty) return 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Build a Set of date-only values for O(1) lookups
    final dateSet = <DateTime>{};
    for (final c in checkins) {
      dateSet.add(DateTime(c.completedDate.year, c.completedDate.month, c.completedDate.day));
    }

    int streak = 0;
    for (int i = 0; i < checkins.length + 1; i++) {
      final expectedDate = today.subtract(Duration(days: i));
      if (dateSet.contains(expectedDate)) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }
}

