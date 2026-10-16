import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal_entry.dart';
import '../models/user_profile.dart';
import '../providers/app_state.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/habit_builder_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _searchQuery = '';
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final profile = appState.userProfile;
    final mealEntries = appState.mealEntries;
    final filteredMeals = mealEntries.where((entry) =>
        entry.foodName.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    final usedSugar = appState.totalSugarToday;
    final targetSugar = appState.sugarLimitGrams;
    final remainingSugar = appState.remainingSugarGrams;
    final sugarPercentage = (usedSugar / targetSugar).clamp(0.0, 1.0);

    final usedCalories = appState.totalCaloriesToday;
    const targetCalories = 1800.0;
    final remainingCalories = (targetCalories - usedCalories).clamp(0.0, targetCalories);
    final caloriesPercentage = (usedCalories / targetCalories).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        titleSpacing: 16,
        toolbarHeight: 70,
        title: Row(
          children: [
            // User Avatar Badge — tappable, navigates to Profile tab
            Semantics(
              button: true,
              label: 'Foto profil. Ketuk untuk membuka halaman profil.',
              child: GestureDetector(
                onTap: () => appState.setTab(4),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.secondaryContainer,
                    border: Border.all(color: AppTheme.primaryContainer, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: profile?.profileImageUrl != null
                        ? Image.network(
                            profile!.profileImageUrl!,
                            fit: BoxFit.cover,
                            width: 44,
                            height: 44,
                            errorBuilder: (context, error, stackTrace) => _buildAvatarInitial(profile.name),
                          )
                        : _buildAvatarInitial(profile?.name ?? 'P'),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Ringkasan Harian',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                  ),
                  Text(
                    '${_formattedDate()} • ${profile?.name ?? "Pengguna"}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppTheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined, color: AppTheme.primary),
            tooltip: 'Uji Notifikasi Pengingat',
            onPressed: () {
              NotificationService.showTestNotification();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notifikasi pengingat berhasil dikirim!'),
                  backgroundColor: AppTheme.secondary,
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Smoker Specific Sensitivity Warning Banner
              if (profile?.isSmoker ?? false) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.alertDangerBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.alertDanger.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppTheme.alertDanger,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.smoking_rooms_rounded, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Status Profil: Perokok Aktif',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: AppTheme.alertDanger,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile?.insulinSensitivityLabel ?? '',
                              style: const TextStyle(fontSize: 12, color: AppTheme.onSurface),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Dual Circular Progress Ring Card (Statistik Gula & Kalori)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [AppTheme.cardShadow],
                ),
                child: Column(
                  children: [
                    // Dual Progress Ring Widget
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: CustomPaint(
                        painter: DualProgressRingPainter(
                          sugarProgress: sugarPercentage,
                          calorieProgress: caloriesPercentage,
                          sugarColor: AppTheme.primary,
                          calorieColor: AppTheme.secondary,
                          backgroundColor: AppTheme.surfaceContainer,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'SISA GULA',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    remainingSugar.toInt().toString(),
                                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                          fontSize: 42,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primary,
                                        ),
                                  ),
                                  Text(
                                    'g',
                                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          color: AppTheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ],
                              ),
                              Container(
                                width: 40,
                                height: 1.5,
                                color: AppTheme.outlineVariant,
                                margin: const EdgeInsets.symmetric(vertical: 6),
                              ),
                              Text(
                                '${remainingCalories.toInt()} kkal sisa',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: AppTheme.secondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Stats Badges Row
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Gula: ${usedSugar.toInt()}/${targetSugar.toInt()}g',
                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.secondary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Kalori: ${(usedCalories / 1000).toStringAsFixed(1)}k/${(targetCalories / 1000).toStringAsFixed(1)}k',
                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // GlukoLens AI Insight Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFFFFF), Color(0xFFF3EEDC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.secondaryContainer, width: 1.5),
                  boxShadow: const [AppTheme.cardShadow],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: AppTheme.onPrimaryContainer,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'GLUKOLENS AI INSIGHT',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primary,
                                      letterSpacing: 1.1,
                                    ),
                              ),
                              const Text(
                                'Status Glukosa: Stabil & Optimal 🟢',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• Analisis Pemicu: Asupan karbohidrat Anda hari ini berasal dari karbo kompleks serat tinggi (Oatmeal GI 55), sehingga glukosa terserap perlahan.\n• Saran Aksi Konkrit: Pertahankan pola makan ini! Luangkan 15 menit jalan santai setelah makan malam untuk memicu otot menyerap glukosa alami tanpa membebani pankreas.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.onSurface,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // CIGARETTE TRACKER CARD (For active/occasional smokers)
              if (profile?.isSmoker ?? false)
                _buildSmokingTrackerCard(context, appState, profile!),

              const SizedBox(height: 12),

              // HABIT BUILDER SECTION
              const HabitBuilderCard(),

              const SizedBox(height: 12),

              // MIDDLE SECTION: Jadwal Makan (Meal Timeline)
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [AppTheme.cardShadow],
                ),
                child: ExpansionTile(
                  initiallyExpanded: false,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Riwayat & Jadwal Makan',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary,
                              ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded, color: AppTheme.primary),
                        onPressed: () {
                          setState(() {
                            _isSearching = !_isSearching;
                            if (!_isSearching) {
                              _searchQuery = '';
                              _searchController.clear();
                            }
                          });
                        },
                      ),
                    ],
                  ),
                  children: [
                    if (_isSearching)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Cari makanan...',
                            prefixIcon: const Icon(Icons.search, size: 20, color: AppTheme.primary),
                            filled: true,
                            fillColor: AppTheme.surfaceContainerLow,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                          ),
                          onChanged: (val) {
                            setState(() {
                              _searchQuery = val;
                            });
                          },
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (filteredMeals.isEmpty && _searchQuery.isNotEmpty)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('Makanan tidak ditemukan.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.onSurfaceVariant)),
                            )
                          else if (mealEntries.isEmpty) ...[
                            _buildMealTimelineCard(
                              time: 'Breakfast • 08:30',
                              title: 'Oatmeal with Blueberries',
                              icon: Icons.restaurant_rounded,
                              isDone: true,
                              sugarGrams: '12g',
                            ),
                            _buildMealTimelineCard(
                              time: 'Lunch • 12:45',
                              title: 'Grilled Chicken Salad',
                              icon: Icons.local_dining_rounded,
                              isDone: true,
                              sugarGrams: '8g',
                            ),
                            _buildMealTimelineCard(
                              time: 'Dinner • 19:00',
                              title: 'Belum Ada Input',
                              icon: Icons.dinner_dining_rounded,
                              isDone: false,
                              isWaiting: true,
                              onAddTap: () => appState.setTab(2),
                            ),
                          ] else ...[
                            ...filteredMeals.map((entry) => _buildUserMealTile(context, entry)),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Rujukan Medis Footnote
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_rounded, size: 16, color: AppTheme.secondary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'GlukoLens Medis Valid: Berdasarkan Konsensus PERKENI Kemenkes RI (2021/2025), ADA Standards of Care, & WHO Sugar Intake Guidelines.',
                        style: const TextStyle(fontSize: 10, color: AppTheme.onSurfaceVariant, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  /// Smoking & Cessation Tracker Card
  Widget _buildSmokingTrackerCard(BuildContext context, AppState appState, UserProfile profile) {
    final smokedToday = appState.smokedCigarettesToday;
    final targetLimit = profile.targetCigarettesLimit > 0 ? profile.targetCigarettesLimit : profile.dailyCigarettesCount;
    final isExceeded = smokedToday > targetLimit && targetLimit > 0;
    final ratio = targetLimit > 0 ? (smokedToday / targetLimit).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [AppTheme.cardShadow],
        border: Border.all(
          color: isExceeded ? AppTheme.alertDanger : AppTheme.outlineVariant,
          width: isExceeded ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isExceeded ? AppTheme.alertDangerBg : AppTheme.surfaceContainerLow,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.smoking_rooms_rounded,
                        color: isExceeded ? AppTheme.alertDanger : AppTheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tracker & Target Rokok',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isExceeded ? AppTheme.alertDanger : AppTheme.primary,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isExceeded ? AppTheme.alertDangerBg : AppTheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isExceeded ? 'Melebihi Target!' : 'Quit Tapering Goal',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isExceeded ? AppTheme.alertDanger : AppTheme.onSecondaryContainer,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$smokedToday',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: isExceeded ? AppTheme.alertDanger : AppTheme.primary,
                              ),
                        ),
                        Flexible(
                          child: Text(
                            ' / $targetLimit batang',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.onSurfaceVariant,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Batas target mengurangi peradangan sel.',
                      style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Action Buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline_rounded, color: AppTheme.outline),
                    onPressed: smokedToday > 0 ? () => appState.logCigaretteDelta(-1) : null,
                  ),
                  ElevatedButton.icon(
                    onPressed: () => appState.logCigaretteDelta(1),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('+1 Batang'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isExceeded ? AppTheme.alertDanger : AppTheme.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(96, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppTheme.surfaceContainerLow,
              color: isExceeded ? AppTheme.alertDanger : AppTheme.secondary,
            ),
          ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.medical_information_rounded, size: 16, color: AppTheme.primary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Peringatan Nikotin: Hindari merokok 1 jam setelah makan karbohidrat agar tidak memicu lonjakan glukosa tinggi.',
                    style: TextStyle(fontSize: 11, color: AppTheme.onSurface, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealTimelineCard({
    required String time,
    required String title,
    required IconData icon,
    required bool isDone,
    bool isWaiting = false,
    String? sugarGrams,
    VoidCallback? onAddTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isWaiting ? AppTheme.surfaceContainerHigh : AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isWaiting ? [] : const [AppTheme.cardShadow],
        border: Border(
          left: BorderSide(
            color: isDone ? AppTheme.secondary : AppTheme.primary,
            width: 4,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone ? AppTheme.secondary : AppTheme.surfaceContainerHighest,
              border: isWaiting ? Border.all(color: AppTheme.primary, width: 2) : null,
            ),
            child: Icon(
              isDone ? Icons.check_rounded : Icons.fiber_manual_record_rounded,
              color: isDone ? Colors.white : AppTheme.primary,
              size: 14,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isWaiting ? FontWeight.bold : FontWeight.w500,
                    color: isWaiting ? AppTheme.primary : AppTheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isWaiting ? AppTheme.onSurfaceVariant : AppTheme.primary,
                    fontStyle: isWaiting ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),
          if (sugarGrams != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.secondaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                sugarGrams,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.onSecondaryContainer,
                ),
              ),
            ),
          ] else if (isWaiting && onAddTap != null) ...[
            ElevatedButton(
              onPressed: onAddTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(70, 32),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Tambah', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUserMealTile(BuildContext context, MealEntry entry) {
    Color badgeColor = AppTheme.alertSafe;
    Color badgeBg = AppTheme.secondaryContainer;
    if (entry.warningLevel == SugarWarningLevel.danger) {
      badgeColor = AppTheme.alertDanger;
      badgeBg = AppTheme.alertDangerBg;
    } else if (entry.warningLevel == SugarWarningLevel.caution) {
      badgeColor = AppTheme.alertCaution;
      badgeBg = AppTheme.alertCautionBg;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppTheme.cardShadow],
        border: Border(
          left: BorderSide(color: badgeColor, width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                  image: entry.imageBytes != null
                      ? DecorationImage(image: MemoryImage(entry.imageBytes!), fit: BoxFit.cover)
                      : null,
                ),
                child: entry.imageBytes == null
                    ? Icon(Icons.fastfood_rounded, color: badgeColor, size: 18)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.foodName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${entry.category.displayName} • ${entry.calories.toInt()} kcal',
                      style: const TextStyle(fontSize: 11, color: AppTheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${entry.sugarGrams}g Gula',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.tips_and_updates_outlined, size: 14, color: AppTheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.mitigationAdvice,
                    style: const TextStyle(fontSize: 11, color: AppTheme.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build avatar with first initial of name
  Widget _buildAvatarInitial(String name) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'P';
    return Container(
      width: 44,
      height: 44,
      color: AppTheme.secondaryContainer,
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
      ),
    );
  }

  /// Format current date in Indonesian
  String _formattedDate() {
    final now = DateTime.now();
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
  }
}

/// Custom Dual Progress Ring Painter (Outer: Sugar, Inner: Calories)
class DualProgressRingPainter extends CustomPainter {
  final double sugarProgress;
  final double calorieProgress;
  final Color sugarColor;
  final Color calorieColor;
  final Color backgroundColor;

  DualProgressRingPainter({
    required this.sugarProgress,
    required this.calorieProgress,
    required this.sugarColor,
    required this.calorieColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 12;
    final innerRadius = outerRadius - 20;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    // Draw Background Circles
    canvas.drawCircle(center, outerRadius, bgPaint);
    canvas.drawCircle(center, innerRadius, bgPaint);

    // Draw Outer Sugar Progress Arc
    final sugarPaint = Paint()
      ..color = sugarColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2;
    final sugarSweep = 2 * math.pi * sugarProgress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      startAngle,
      sugarSweep,
      false,
      sugarPaint,
    );

    // Draw Inner Calorie Progress Arc
    final caloriePaint = Paint()
      ..color = calorieColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    final calorieSweep = 2 * math.pi * calorieProgress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerRadius),
      startAngle,
      calorieSweep,
      false,
      caloriePaint,
    );
  }

  @override
  bool shouldRepaint(covariant DualProgressRingPainter oldDelegate) {
    return oldDelegate.sugarProgress != sugarProgress ||
        oldDelegate.calorieProgress != calorieProgress ||
        oldDelegate.sugarColor != sugarColor ||
        oldDelegate.calorieColor != calorieColor;
  }
}
