import 'package:flutter/material.dart';
import '../models/notification_settings.dart';
import '../services/notification_service.dart';

/// Provides [NotificationSettings] state across the widget tree.
/// On creation, loads persisted settings from SharedPreferences and
/// re-schedules all notifications to match stored preferences.
class NotificationSettingsProvider extends ChangeNotifier {
  NotificationSettings _settings = const NotificationSettings();
  bool _isLoading = true;

  NotificationSettings get settings => _settings;
  bool get isLoading => _isLoading;

  NotificationSettingsProvider() {
    _init();
  }

  Future<void> _init() async {
    _settings = await NotificationSettings.load();
    _isLoading = false;
    notifyListeners();
    // Re-apply schedules in case the app restarted
    await NotificationService.rescheduleFromSettings(_settings);
  }

  /// Update settings, persist them, then reschedule all notifications.
  Future<void> updateSettings(NotificationSettings newSettings) async {
    _settings = newSettings;
    notifyListeners();
    await newSettings.save();
    await NotificationService.rescheduleFromSettings(newSettings);
  }

  /// Toggle a single slot and persist immediately.
  Future<void> toggleBreakfast(bool enabled) async {
    await updateSettings(_settings.copyWith(breakfastEnabled: enabled));
  }

  Future<void> toggleLunch(bool enabled) async {
    await updateSettings(_settings.copyWith(lunchEnabled: enabled));
  }

  Future<void> toggleDinner(bool enabled) async {
    await updateSettings(_settings.copyWith(dinnerEnabled: enabled));
  }

  Future<void> toggleStreak(bool enabled) async {
    await updateSettings(_settings.copyWith(streakReminderEnabled: enabled));
  }
}
