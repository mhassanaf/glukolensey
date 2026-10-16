import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal_entry.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: Text(
          'Tren & Laporan AI',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppTheme.onSurfaceVariant),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.onSurfaceVariant,
          indicatorColor: AppTheme.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(text: 'Laporan Harian'),
            Tab(text: 'Tren Mingguan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDailyReportTab(context),
          _buildWeeklyReportTab(context),
        ],
      ),
    );
  }

  /// Tab 1: Daily Session Breakdown
  Widget _buildDailyReportTab(BuildContext context) {
    final appState = context.watch<AppState>();
    final mealEntries = appState.todayMealEntries;

    Map<MealCategory, List<MealEntry>> grouped = {
      MealCategory.breakfast: [],
      MealCategory.lunch: [],
      MealCategory.dinner: [],
      MealCategory.snacks: [],
    };

    for (var entry in mealEntries) {
      grouped[entry.category]?.add(entry);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Daily Summary Bento Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [AppTheme.cardShadow],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(child: _buildSummaryItem('Total Gula', '${appState.totalSugarToday.toStringAsFixed(1)} g', AppTheme.primary)),
                Container(height: 36, width: 1, color: AppTheme.outlineVariant),
                Expanded(child: _buildSummaryItem('Total Kalori', '${appState.totalCaloriesToday.toInt()} kcal', AppTheme.secondary)),
                Container(height: 36, width: 1, color: AppTheme.outlineVariant),
                Expanded(child: _buildSummaryItem('Batas Aman', '${appState.sugarLimitGrams.toInt()} g', AppTheme.onSurface)),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Rincian Sesi Makan Hari Ini',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
          ),
          const SizedBox(height: 12),

          ...MealCategory.values.map((cat) {
            final entries = grouped[cat] ?? [];
            final catSugar = entries.fold(0.0, (sum, e) => sum + e.sugarGrams);
            final catCalories = entries.fold(0.0, (sum, e) => sum + e.calories);

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [AppTheme.cardShadow],
              ),
              child: ExpansionTile(
                initiallyExpanded: false,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppTheme.surfaceContainerLow,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    cat == MealCategory.breakfast
                        ? Icons.wb_twilight_rounded
                        : cat == MealCategory.lunch
                            ? Icons.wb_sunny_rounded
                            : cat == MealCategory.dinner
                                ? Icons.nights_stay_rounded
                                : Icons.cookie_rounded,
                    color: AppTheme.primary,
                  ),
                ),
                title: Text(
                  cat.displayName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primary),
                ),
                subtitle: Text(
                  '${entries.length} Item • ${catSugar.toStringAsFixed(1)}g Gula (${catCalories.toInt()} kcal)',
                  style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant),
                ),
                children: entries.isEmpty
                    ? [
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'Belum ada makanan dicatat untuk sesi ini.',
                            style: TextStyle(color: AppTheme.onSurfaceVariant, fontSize: 13),
                          ),
                        )
                      ]
                    : entries.map((e) => ListTile(
                          title: Text(e.foodName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primary)),
                          subtitle: Text(e.mitigationAdvice, style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${e.sugarGrams}g',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSecondaryContainer, fontSize: 13),
                            ),
                          ),
                        )).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// Tab 2: Weekly Report Trend Chart & AI Insights (Real Dynamic Data)
  Widget _buildWeeklyReportTab(BuildContext context) {
    final appState = context.watch<AppState>();
    final weeklyData = appState.last7DaysMealData;
    final limit = appState.sugarLimitGrams;

    // Calculate real stats
    final totalSugar7Days = weeklyData.fold(0.0, (sum, item) => sum + (item['sugar'] as double));
    final avgDailySugar = totalSugar7Days / 7.0;
    
    // Count days within safe sugar limit
    final safeDaysCount = weeklyData.where((item) => (item['sugar'] as double) <= limit).length;
    final stabilityPercent = ((safeDaysCount / 7.0) * 100).round();

    // Find max sugar for bar scale
    double maxSugar = limit;
    Map<String, dynamic>? peakDay;
    Map<String, dynamic>? optimalDay;

    for (var item in weeklyData) {
      final sugar = item['sugar'] as double;
      if (sugar > maxSugar) maxSugar = sugar;
      if (peakDay == null || sugar > (peakDay['sugar'] as double)) {
        peakDay = item;
      }
      if (sugar > 0 && (optimalDay == null || sugar < (optimalDay['sugar'] as double))) {
        optimalDay = item;
      }
    }

    final maxScale = maxSugar > 0 ? maxSugar * 1.25 : limit * 1.25;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Weekly Summary Cards Row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [AppTheme.cardShadow],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RATA-RATA HARIAN',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.0),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${avgDailySugar.toStringAsFixed(1)}g',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 26, color: AppTheme.primary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        avgDailySugar <= limit
                            ? 'di bawah batas ${limit.toInt()}g'
                            : 'melebihi batas ${limit.toInt()}g',
                        style: TextStyle(
                          fontSize: 11,
                          color: avgDailySugar <= limit ? AppTheme.secondary : AppTheme.alertDanger,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [AppTheme.cardShadow],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'STATUS KESTABILAN',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.0),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$stabilityPercent%',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 26,
                          color: stabilityPercent >= 70 ? AppTheme.secondary : AppTheme.alertDanger,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stabilityPercent >= 80
                            ? 'Zona Aman Optimal'
                            : stabilityPercent >= 50
                                ? 'Perlu Pengawasan'
                                : 'Risiko Tinggi',
                        style: TextStyle(
                          fontSize: 11,
                          color: stabilityPercent >= 70 ? AppTheme.secondary : AppTheme.alertDanger,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Weekly Trend Chart Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [AppTheme.cardShadow],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tren Konsumsi Gula 7 Hari',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Acuan Batas Aman: ${limit.toInt()}g Gula/Hari',
                  style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant),
                ),
                const SizedBox(height: 24),

                // Custom Bar Chart View
                SizedBox(
                  height: 160,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: weeklyData.map((item) {
                      final sugar = item['sugar'] as double;
                      final day = item['day'] as String;
                      final isToday = item['isToday'] as bool;

                      final heightRatio = (sugar / maxScale).clamp(0.06, 1.0);
                      Color barColor = AppTheme.primary;
                      if (sugar > limit) {
                        barColor = AppTheme.alertDanger;
                      } else if (sugar > 0 && optimalDay != null && item['day'] == optimalDay['day']) {
                        barColor = AppTheme.secondary;
                      }

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${sugar.toStringAsFixed(sugar % 1 == 0 ? 0 : 1)}g',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: barColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 22,
                            height: 100 * heightRatio,
                            decoration: BoxDecoration(
                              color: sugar == 0 ? AppTheme.outlineVariant.withValues(alpha: 0.5) : barColor,
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            day,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                              color: isToday ? AppTheme.primary : AppTheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Legend Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: _buildChartLegend(
                        color: AppTheme.secondary,
                        label: optimalDay != null && (optimalDay['sugar'] as double) > 0
                            ? 'Terendah (${optimalDay['day']} ${(optimalDay['sugar'] as double).toStringAsFixed(1)}g)'
                            : 'Aman (<= ${limit.toInt()}g)',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildChartLegend(
                        color: AppTheme.alertDanger,
                        label: peakDay != null && (peakDay['sugar'] as double) > limit
                            ? 'Melebihi Batas (${peakDay['day']} ${(peakDay['sugar'] as double).toStringAsFixed(1)}g)'
                            : 'Melebihi Batas',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // AI Weekly Insight Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [AppTheme.level2Shadow],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: AppTheme.onPrimaryContainer, size: 24),
                    SizedBox(width: 10),
                    Text(
                      'AI Insight Evaluasi Mingguan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  avgDailySugar == 0
                      ? 'Belum ada data pencatatan makanan untuk 7 hari terakhir. Mulailah memindai makanan harian Anda dengan Kamera AI untuk mendapatkan evaluasi nutrisi otomatis!'
                      : stabilityPercent >= 80
                          ? 'Performa konsumsi gula minggu ini sangat baik dengan rata-rata ${avgDailySugar.toStringAsFixed(1)}g per hari, di bawah batas aman ${limit.toInt()}g.'
                          : 'Perhatian: Terjadi lonjakan gula darah pada beberapa hari. Rata-rata harian Anda ${avgDailySugar.toStringAsFixed(1)}g.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline_rounded, color: AppTheme.onPrimaryContainer, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          stabilityPercent >= 80
                              ? 'Saran: Pertahankan pola makan kaya serat dan kurangi minuman manis di sela-sela aktivitas.'
                              : 'Saran: Perhatikan porsi karbohidrat sederhana dan perbanyak konsumsi sayuran ber-GI rendah.',
                          style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant)),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ),
      ],
    );
  }

  Widget _buildChartLegend({required Color color, required String label}) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.onSurfaceVariant),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ),
      ],
    );
  }
}
