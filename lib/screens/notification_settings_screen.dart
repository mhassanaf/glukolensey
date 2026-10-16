import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/notification_settings.dart';
import '../providers/notification_settings_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

/// Full-page notification schedule configuration screen.
/// Accessible from Profile screen → "Pengaturan Notifikasi" card.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  // Local draft of settings — applied on "Simpan"
  late NotificationSettings _draft;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _draft = context.read<NotificationSettingsProvider>().settings;
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<TimeOfDay?> _pickTime(TimeOfDay initial) async {
    return showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          timePickerTheme: TimePickerThemeData(
            backgroundColor: AppTheme.surfaceContainerLowest,
            dialHandColor: AppTheme.primary,
            dialBackgroundColor: AppTheme.surfaceContainerLow,
            hourMinuteColor: AppTheme.primaryContainer,
            hourMinuteTextColor: AppTheme.onPrimaryContainer,
            dayPeriodColor: AppTheme.secondaryContainer,
            dayPeriodTextColor: AppTheme.onSecondaryContainer,
            entryModeIconColor: AppTheme.primary,
          ),
          colorScheme: ColorScheme.light(
            primary: AppTheme.primary,
            onPrimary: Colors.white,
            surface: AppTheme.surfaceContainerLowest,
          ),
        ),
        child: child!,
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      await context
          .read<NotificationSettingsProvider>()
          .updateSettings(_draft);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text(
                  'Pengingat berhasil diperbarui!',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            backgroundColor: AppTheme.secondary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            margin: const EdgeInsets.all(16),
          ),
        );
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppTheme.primary, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Pengaturan Pengingat',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Info Banner ──
            _buildInfoBanner(),

            const SizedBox(height: 24),

            // ── Pengingat Scan Makan ──
            _buildSectionHeader(
              icon: Icons.restaurant_menu_rounded,
              title: 'Pengingat Scan Makan',
              subtitle:
                  'Notifikasi muncul ${_draft.mealReminderOffsetMinutes} menit sebelum jam makan',
            ),

            const SizedBox(height: 12),

            _buildMealReminderCard(
              slot: 'breakfast',
              emoji: '🍳',
              label: 'Sarapan',
              mealTime: _draft.breakfastTime,
              notifTime: _draft.breakfastNotifTime,
              enabled: _draft.breakfastEnabled,
              onToggle: (v) =>
                  setState(() => _draft = _draft.copyWith(breakfastEnabled: v)),
              onPickTime: () async {
                final picked = await _pickTime(_draft.breakfastTime);
                if (picked != null) {
                  setState(
                      () => _draft = _draft.copyWith(breakfastTime: picked));
                }
              },
            ),

            const SizedBox(height: 12),

            _buildMealReminderCard(
              slot: 'lunch',
              emoji: '🍱',
              label: 'Makan Siang',
              mealTime: _draft.lunchTime,
              notifTime: _draft.lunchNotifTime,
              enabled: _draft.lunchEnabled,
              onToggle: (v) =>
                  setState(() => _draft = _draft.copyWith(lunchEnabled: v)),
              onPickTime: () async {
                final picked = await _pickTime(_draft.lunchTime);
                if (picked != null) {
                  setState(() => _draft = _draft.copyWith(lunchTime: picked));
                }
              },
            ),

            const SizedBox(height: 12),

            _buildMealReminderCard(
              slot: 'dinner',
              emoji: '🍽️',
              label: 'Makan Malam',
              mealTime: _draft.dinnerTime,
              notifTime: _draft.dinnerNotifTime,
              enabled: _draft.dinnerEnabled,
              onToggle: (v) =>
                  setState(() => _draft = _draft.copyWith(dinnerEnabled: v)),
              onPickTime: () async {
                final picked = await _pickTime(_draft.dinnerTime);
                if (picked != null) {
                  setState(() => _draft = _draft.copyWith(dinnerTime: picked));
                }
              },
            ),

            const SizedBox(height: 28),

            // ── Pengingat Streak Harian ──
            _buildSectionHeader(
              icon: Icons.local_fire_department_rounded,
              title: 'Pengingat Streak Harian',
              subtitle: 'Pengingat malam untuk mengisi checkin kebiasaan sehat',
            ),

            const SizedBox(height: 12),

            _buildStreakReminderCard(),

            const SizedBox(height: 32),

            // ── Save Button ──
            _buildSaveButton(),

            const SizedBox(height: 16),

            // ── Preview Button ──
            _buildPreviewButton(),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryContainer, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppTheme.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Notifikasi makan muncul otomatis 30 menit sebelum jam makanmu. Atur jam makanmu di bawah ini.',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.primary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.onPrimaryContainer, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.onSurface,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMealReminderCard({
    required String slot,
    required String emoji,
    required String label,
    required TimeOfDay mealTime,
    required TimeOfDay notifTime,
    required bool enabled,
    required ValueChanged<bool> onToggle,
    required VoidCallback onPickTime,
  }) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1.0 : 0.55,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [AppTheme.cardShadow],
          border: Border.all(
            color: enabled
                ? AppTheme.primaryContainer
                : AppTheme.outlineVariant,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: emoji + label + toggle
            Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.onSurface,
                    ),
                  ),
                ),
                Switch.adaptive(
                  value: enabled,
                  onChanged: onToggle,
                  activeColor: AppTheme.primary,
                ),
              ],
            ),

            if (enabled) ...[
              const SizedBox(height: 12),
              const Divider(color: AppTheme.outlineVariant, height: 1),
              const SizedBox(height: 12),

              // Meal time picker row
              Row(
                children: [
                  Expanded(
                    child: _buildTimeInfo(
                      icon: Icons.restaurant_rounded,
                      label: 'Jam Makan',
                      time: _formatTime(mealTime),
                      color: AppTheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTimeInfo(
                      icon: Icons.notifications_active_rounded,
                      label: 'Notifikasi Muncul',
                      time: _formatTime(notifTime),
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Pick time button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onPickTime,
                  icon: const Icon(Icons.access_time_rounded, size: 18),
                  label: const Text('Ubah Jam Makan'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    side: const BorderSide(color: AppTheme.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimeInfo({
    required IconData icon,
    required String label,
    required String time,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: AppTheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          time,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildStreakReminderCard() {
    final enabled = _draft.streakReminderEnabled;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1.0 : 0.55,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [AppTheme.cardShadow],
          border: Border.all(
            color: enabled
                ? AppTheme.secondaryContainer
                : AppTheme.outlineVariant,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Streak Kebiasaan Harian',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.onSurface,
                    ),
                  ),
                ),
                Switch.adaptive(
                  value: enabled,
                  onChanged: (v) => setState(
                      () => _draft = _draft.copyWith(streakReminderEnabled: v)),
                  activeColor: AppTheme.secondary,
                ),
              ],
            ),
            if (enabled) ...[
              const SizedBox(height: 12),
              const Divider(color: AppTheme.outlineVariant, height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildTimeInfo(
                      icon: Icons.notifications_rounded,
                      label: 'Jam Pengingat',
                      time: _formatTime(_draft.streakReminderTime),
                      color: AppTheme.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        Text(
                          'Pengingat untuk checkin\nkebiasaan sehat malam ini',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final picked =
                        await _pickTime(_draft.streakReminderTime);
                    if (picked != null) {
                      setState(() => _draft =
                          _draft.copyWith(streakReminderTime: picked));
                    }
                  },
                  icon: const Icon(Icons.access_time_rounded, size: 18),
                  label: const Text('Ubah Jam Pengingat'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.secondary,
                    side: BorderSide(color: AppTheme.secondary, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton.icon(
      onPressed: _isSaving ? null : _save,
      icon: _isSaving
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.check_circle_rounded, size: 20),
      label: Text(
        _isSaving ? 'Menyimpan...' : 'Simpan & Terapkan Sekarang',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        elevation: 2,
      ),
    );
  }

  Widget _buildPreviewButton() {
    return OutlinedButton.icon(
      onPressed: () async {
        await NotificationService.previewMealNotification('breakfast');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.notifications_active_rounded,
                      color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text('Notifikasi preview dikirim! Cek status bar kamu.'),
                ],
              ),
              backgroundColor: AppTheme.onSurfaceVariant,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              margin: const EdgeInsets.all(16),
            ),
          );
        }
      },
      icon: const Icon(Icons.preview_rounded, size: 20),
      label: const Text(
        'Coba Kirim Notifikasi Sekarang',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.onSurfaceVariant,
        side: const BorderSide(color: AppTheme.outlineVariant, width: 1.5),
        minimumSize: const Size(double.infinity, 48),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}
