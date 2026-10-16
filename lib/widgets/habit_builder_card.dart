import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

/// Habit Builder Card widget displayed on the Dashboard.
/// Shows user's healthy habits with streak counters and check-in buttons.
class HabitBuilderCard extends StatefulWidget {
  const HabitBuilderCard({super.key});

  @override
  State<HabitBuilderCard> createState() => _HabitBuilderCardState();
}

class _HabitBuilderCardState extends State<HabitBuilderCard> {
  /// Suggested default habits for first-time users
  static const List<Map<String, String>> _defaultSuggestions = [
    {'icon': '💧', 'name': 'Minum 8 Gelas Air'},
    {'icon': '🚶', 'name': 'Jalan Kaki 30 Menit'},
    {'icon': '🥗', 'name': 'Makan Sayur/Buah'},
    {'icon': '💊', 'name': 'Minum Obat Tepat Waktu'},
    {'icon': '😴', 'name': 'Tidur Sebelum Jam 22:00'},
  ];

  /// Track which habits are animating a check-in bounce
  final Set<String> _animatingIds = {};

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final habits = appState.habits;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [AppTheme.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppTheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppTheme.onSecondaryContainer,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kebiasaan Sehat',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 6),
              // Action Buttons Row (Kelola & Tambah)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    button: true,
                    label: 'Kelola kebiasaan',
                    child: Material(
                      color: AppTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () => _showManageHabitsBottomSheet(context, appState),
                        borderRadius: BorderRadius.circular(12),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.tune_rounded, size: 15, color: AppTheme.primary),
                              SizedBox(width: 3),
                              Text(
                                'Kelola',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Semantics(
                    button: true,
                    label: 'Tambah kebiasaan baru',
                    child: Material(
                      color: AppTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () => _showAddHabitDialog(context, appState),
                        borderRadius: BorderRadius.circular(12),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_rounded, size: 16, color: AppTheme.secondary),
                              SizedBox(width: 3),
                              Text(
                                'Tambah',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Habit List or Empty State
          if (habits.isEmpty)
            _buildEmptyState(context, appState)
          else
            ...habits.map((habit) => _buildHabitTile(context, appState, habit)),
        ],
      ),
    );
  }

  /// Empty state with suggestion chips
  Widget _buildEmptyState(BuildContext context, AppState appState) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.track_changes_rounded,
                size: 36,
                color: AppTheme.outline,
              ),
              const SizedBox(height: 8),
              Text(
                'Mulai bangun kebiasaan sehat!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.onSurface,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih kebiasaan di bawah atau buat sendiri.',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _defaultSuggestions.map((s) {
                  return _buildSuggestionChip(
                    context,
                    appState,
                    s['icon']!,
                    s['name']!,
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSuggestionChip(
    BuildContext context,
    AppState appState,
    String icon,
    String name,
  ) {
    return Semantics(
      button: true,
      label: 'Tambah kebiasaan: $name',
      child: Material(
        color: AppTheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => appState.addHabit(name, icon),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(icon, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.onSecondaryContainer,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Individual habit tile with streak badge and check-in button
  Widget _buildHabitTile(BuildContext context, AppState appState, habit) {
    final isCheckedIn = appState.isCheckedInToday(habit.id);
    final streak = appState.currentStreak(habit.id);
    final isAnimating = _animatingIds.contains(habit.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isCheckedIn
              ? AppTheme.alertSafeBg.withValues(alpha: 0.5)
              : AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCheckedIn
                ? AppTheme.alertSafe.withValues(alpha: 0.4)
                : AppTheme.outlineVariant.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Habit Icon
            Text(habit.icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),

            // Name + Streak
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primary,
                          decoration: isCheckedIn ? TextDecoration.lineThrough : null,
                          decorationColor: AppTheme.alertSafe,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        '🔥',
                        style: TextStyle(
                          fontSize: 14,
                          color: streak > 0 ? null : AppTheme.outline,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          streak > 0 ? '$streak hari berturut-turut' : 'Belum ada streak',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: streak > 0 ? FontWeight.w600 : FontWeight.w400,
                            color: streak > 0 ? AppTheme.alertCaution : AppTheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Check-in Button
            AnimatedScale(
              scale: isAnimating ? 1.25 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack,
              child: Semantics(
                button: true,
                label: isCheckedIn
                    ? 'Sudah check-in kebiasaan ${habit.name}'
                    : 'Check-in kebiasaan ${habit.name}',
                child: Material(
                  color: isCheckedIn ? AppTheme.alertSafe : AppTheme.primary,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: isCheckedIn
                        ? null
                        : () => _handleCheckin(appState, habit.id),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCheckedIn
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isCheckedIn ? 'Selesai' : 'Check-in',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Handle check-in with micro-animation bounce
  Future<void> _handleCheckin(AppState appState, String habitId) async {
    setState(() => _animatingIds.add(habitId));
    await appState.checkinHabit(habitId);

    // Bounce animation delay
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      setState(() => _animatingIds.remove(habitId));
    }
  }

  /// Show dialog to add a new custom habit
  void _showAddHabitDialog(BuildContext context, AppState appState) {
    final nameController = TextEditingController();
    String selectedIcon = '✅';

    final iconOptions = ['💧', '🚶', '🥗', '💊', '😴', '🏋️', '📖', '🧘', '🎯', '❤️', '🍎', '✅'];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppTheme.surfaceContainerLowest,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text(
                'Kebiasaan Baru',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon Picker
                  Text(
                    'Pilih Ikon',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: iconOptions.map((icon) {
                      final isSelected = icon == selectedIcon;
                      return GestureDetector(
                        onTap: () => setDialogState(() => selectedIcon = icon),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primaryContainer
                                : AppTheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primary
                                  : AppTheme.outlineVariant,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(icon, style: const TextStyle(fontSize: 20)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Name Text Field
                  TextField(
                    controller: nameController,
                    maxLength: 40,
                    decoration: InputDecoration(
                      labelText: 'Nama Kebiasaan',
                      labelStyle: const TextStyle(color: AppTheme.onSurfaceVariant),
                      hintText: 'e.g. Jalan Kaki 30 Menit',
                      hintStyle: TextStyle(color: AppTheme.outline.withValues(alpha: 0.6)),
                      counterStyle: const TextStyle(fontSize: 10, color: AppTheme.outline),
                      filled: true,
                      fillColor: AppTheme.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppTheme.outlineVariant),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppTheme.primary, width: 2),
                      ),
                    ),
                    style: const TextStyle(color: AppTheme.onSurface),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: AppTheme.onSurfaceVariant),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty) {
                      appState.addHabit(name, selectedIcon);
                      Navigator.pop(ctx);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    minimumSize: const Size(80, 40),
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Show modal bottom sheet to manage habits (archive or restore without deleting history)
  void _showManageHabitsBottomSheet(BuildContext context, AppState appState) {
    appState.loadArchivedHabits();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Consumer<AppState>(
          builder: (ctx, state, _) {
            final activeList = state.habits;
            final archivedList = state.archivedHabits;

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.65,
              maxChildSize: 0.9,
              minChildSize: 0.4,
              builder: (ctx, scrollController) {
                return SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle bar
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppTheme.outlineVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Title
                      Text(
                        'Kelola Kebiasaan Sehat',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Mengarsipkan kebiasaan akan menyembunyikannya dari tampilan harian tanpa menghapus data riwayat check-in sebelumnya.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 20),

                      // Active Habits Section
                      Row(
                        children: [
                          const Icon(Icons.check_circle_outline_rounded,
                              size: 18, color: AppTheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Kebiasaan Aktif (${activeList.length})',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      if (activeList.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Belum ada kebiasaan aktif.',
                            style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.onSurfaceVariant,
                                fontStyle: FontStyle.italic),
                          ),
                        )
                      else
                        ...activeList.map((h) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Text(h.icon, style: const TextStyle(fontSize: 20)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      h.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => state.archiveHabit(h.id),
                                    icon: const Icon(Icons.archive_outlined, size: 16),
                                    label: const Text('Arsipkan'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppTheme.alertCaution,
                                      side: const BorderSide(color: AppTheme.alertCaution),
                                      minimumSize: const Size(90, 34),
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      textStyle: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            )),

                      const SizedBox(height: 24),

                      // Archived Habits Section
                      Row(
                        children: [
                          const Icon(Icons.archive_rounded,
                              size: 18, color: AppTheme.outline),
                          const SizedBox(width: 8),
                          Text(
                            'Kebiasaan Diarsipkan (${archivedList.length})',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      if (archivedList.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Tidak ada kebiasaan yang diarsipkan.',
                            style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.onSurfaceVariant,
                                fontStyle: FontStyle.italic),
                          ),
                        )
                      else
                        ...archivedList.map((h) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceContainerLow.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: AppTheme.outlineVariant.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                children: [
                                  Text(h.icon, style: const TextStyle(fontSize: 20)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      h.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: () => state.restoreHabit(h.id),
                                    icon: const Icon(Icons.unarchive_rounded, size: 16),
                                    label: const Text('Pulihkan'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.secondary,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(90, 34),
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      textStyle: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

