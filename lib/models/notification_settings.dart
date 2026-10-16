import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores user-configurable notification schedule preferences.
/// All times are persisted to SharedPreferences so they survive app restarts.
class NotificationSettings {
  // ─── Meal times (what time the user actually eats) ───────────────────────
  final TimeOfDay breakfastTime;
  final TimeOfDay lunchTime;
  final TimeOfDay dinnerTime;

  // ─── Streak reminder time ─────────────────────────────────────────────────
  final TimeOfDay streakReminderTime;

  // ─── Toggle per notification slot ────────────────────────────────────────
  final bool breakfastEnabled;
  final bool lunchEnabled;
  final bool dinnerEnabled;
  final bool streakReminderEnabled;

  /// Minutes before meal time to fire the scan reminder. Default: 30.
  final int mealReminderOffsetMinutes;

  const NotificationSettings({
    this.breakfastTime = const TimeOfDay(hour: 7, minute: 0),
    this.lunchTime = const TimeOfDay(hour: 12, minute: 0),
    this.dinnerTime = const TimeOfDay(hour: 18, minute: 0),
    this.streakReminderTime = const TimeOfDay(hour: 20, minute: 0),
    this.breakfastEnabled = true,
    this.lunchEnabled = true,
    this.dinnerEnabled = true,
    this.streakReminderEnabled = true,
    this.mealReminderOffsetMinutes = 30,
  });

  // ─── Derived: actual notification fire times ──────────────────────────────

  TimeOfDay get breakfastNotifTime =>
      _subtractMinutes(breakfastTime, mealReminderOffsetMinutes);

  TimeOfDay get lunchNotifTime =>
      _subtractMinutes(lunchTime, mealReminderOffsetMinutes);

  TimeOfDay get dinnerNotifTime =>
      _subtractMinutes(dinnerTime, mealReminderOffsetMinutes);

  static TimeOfDay _subtractMinutes(TimeOfDay t, int minutes) {
    final totalMinutes = t.hour * 60 + t.minute - minutes;
    final clamped = totalMinutes.clamp(0, 23 * 60 + 59);
    return TimeOfDay(hour: clamped ~/ 60, minute: clamped % 60);
  }

  // ─── SharedPreferences keys ───────────────────────────────────────────────
  static const _kBreakfastHour = 'notif_breakfast_hour';
  static const _kBreakfastMinute = 'notif_breakfast_minute';
  static const _kLunchHour = 'notif_lunch_hour';
  static const _kLunchMinute = 'notif_lunch_minute';
  static const _kDinnerHour = 'notif_dinner_hour';
  static const _kDinnerMinute = 'notif_dinner_minute';
  static const _kStreakHour = 'notif_streak_hour';
  static const _kStreakMinute = 'notif_streak_minute';
  static const _kBreakfastEnabled = 'notif_breakfast_enabled';
  static const _kLunchEnabled = 'notif_lunch_enabled';
  static const _kDinnerEnabled = 'notif_dinner_enabled';
  static const _kStreakEnabled = 'notif_streak_enabled';
  static const _kOffsetMinutes = 'notif_offset_minutes';

  // ─── Persistence ─────────────────────────────────────────────────────────

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kBreakfastHour, breakfastTime.hour);
    await prefs.setInt(_kBreakfastMinute, breakfastTime.minute);
    await prefs.setInt(_kLunchHour, lunchTime.hour);
    await prefs.setInt(_kLunchMinute, lunchTime.minute);
    await prefs.setInt(_kDinnerHour, dinnerTime.hour);
    await prefs.setInt(_kDinnerMinute, dinnerTime.minute);
    await prefs.setInt(_kStreakHour, streakReminderTime.hour);
    await prefs.setInt(_kStreakMinute, streakReminderTime.minute);
    await prefs.setBool(_kBreakfastEnabled, breakfastEnabled);
    await prefs.setBool(_kLunchEnabled, lunchEnabled);
    await prefs.setBool(_kDinnerEnabled, dinnerEnabled);
    await prefs.setBool(_kStreakEnabled, streakReminderEnabled);
    await prefs.setInt(_kOffsetMinutes, mealReminderOffsetMinutes);
  }

  static Future<NotificationSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return NotificationSettings(
      breakfastTime: TimeOfDay(
        hour: prefs.getInt(_kBreakfastHour) ?? 7,
        minute: prefs.getInt(_kBreakfastMinute) ?? 0,
      ),
      lunchTime: TimeOfDay(
        hour: prefs.getInt(_kLunchHour) ?? 12,
        minute: prefs.getInt(_kLunchMinute) ?? 0,
      ),
      dinnerTime: TimeOfDay(
        hour: prefs.getInt(_kDinnerHour) ?? 18,
        minute: prefs.getInt(_kDinnerMinute) ?? 0,
      ),
      streakReminderTime: TimeOfDay(
        hour: prefs.getInt(_kStreakHour) ?? 20,
        minute: prefs.getInt(_kStreakMinute) ?? 0,
      ),
      breakfastEnabled: prefs.getBool(_kBreakfastEnabled) ?? true,
      lunchEnabled: prefs.getBool(_kLunchEnabled) ?? true,
      dinnerEnabled: prefs.getBool(_kDinnerEnabled) ?? true,
      streakReminderEnabled: prefs.getBool(_kStreakEnabled) ?? true,
      mealReminderOffsetMinutes: prefs.getInt(_kOffsetMinutes) ?? 30,
    );
  }

  // ─── copyWith ─────────────────────────────────────────────────────────────

  NotificationSettings copyWith({
    TimeOfDay? breakfastTime,
    TimeOfDay? lunchTime,
    TimeOfDay? dinnerTime,
    TimeOfDay? streakReminderTime,
    bool? breakfastEnabled,
    bool? lunchEnabled,
    bool? dinnerEnabled,
    bool? streakReminderEnabled,
    int? mealReminderOffsetMinutes,
  }) {
    return NotificationSettings(
      breakfastTime: breakfastTime ?? this.breakfastTime,
      lunchTime: lunchTime ?? this.lunchTime,
      dinnerTime: dinnerTime ?? this.dinnerTime,
      streakReminderTime: streakReminderTime ?? this.streakReminderTime,
      breakfastEnabled: breakfastEnabled ?? this.breakfastEnabled,
      lunchEnabled: lunchEnabled ?? this.lunchEnabled,
      dinnerEnabled: dinnerEnabled ?? this.dinnerEnabled,
      streakReminderEnabled:
          streakReminderEnabled ?? this.streakReminderEnabled,
      mealReminderOffsetMinutes:
          mealReminderOffsetMinutes ?? this.mealReminderOffsetMinutes,
    );
  }
}
