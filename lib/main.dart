import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'providers/notification_settings_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/medical_profiling_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/ai_scanner_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/education_screen.dart';
import 'screens/profile_screen.dart';
import 'services/notification_service.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize(
    url: 'https://vqkxokrrbnihmzafqaff.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZxa3hva3JyYm5paG16YWZxYWZmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQ4NzI4NjcsImV4cCI6MjEwMDQ0ODg2N30.hj2yBHyzn15JzA-KVmm-Q_NXoYAP0jTshq9_zUXLhNU',
  );
  await NotificationService.initialize();
  await NotificationService.scheduleAllReminders();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => NotificationSettingsProvider()),
      ],
      child: const GlukoLensApp(),
    ),
  );
}

class GlukoLensApp extends StatelessWidget {
  const GlukoLensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GlukoLens - AI Diabetes Nutrition Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const RootFlowRouter(),
    );
  }
}

/// RootFlowRouter handles linear mandatory workflow step-by-step
class RootFlowRouter extends StatelessWidget {
  const RootFlowRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    // Step 1: Strict Authentication Check (Login/Register)
    // If user is not logged in OR Supabase session is invalid -> Force AuthScreen
    if (!appState.isLoggedIn || SupabaseService.currentUser == null) {
      return const AuthScreen();
    }

    // Loading: Fetching profile from Supabase (show loading indicator)
    if (appState.isLoadingProfile) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Memuat data profil Anda...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    // Step 2: Mandatory Medical Profiling (Linear Flow - Cannot skip)
    if (!appState.hasCompletedProfiling) {
      return const MedicalProfilingScreen();
    }

    // Step 3: Short 3-slide Onboarding Guide
    if (!appState.hasCompletedOnboarding) {
      return const OnboardingScreen();
    }

    // Step 4: Main Application Navigation Hub (5 Tabs: Dashboard, Reports, Camera FAB, Education, Profile)
    return const MainNavigationHub();
  }
}

/// MainNavigationHub with notification tap routing
class MainNavigationHub extends StatefulWidget {
  const MainNavigationHub({super.key});

  @override
  State<MainNavigationHub> createState() => _MainNavigationHubState();
}

class _MainNavigationHubState extends State<MainNavigationHub> {
  @override
  void initState() {
    super.initState();
    // Wire up notification tap -> navigate to correct tab
    NotificationService.onNotificationTap = (tabIndex) {
      if (mounted) {
        context.read<AppState>().setTab(tabIndex);
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    // 5 Navigation Screen Tabs:
    // Tab 0: Beranda (Dashboard)
    // Tab 1: Laporan (Reports & Analytics)
    // Tab 2: Kamera AI (AI Food Scanner)
    // Tab 3: Resep & Edukasi (Recipes & Education Database)
    // Tab 4: Profil (User Profile & Medical Settings)
    final List<Widget> screens = const [
      DashboardScreen(),
      ReportsScreen(),
      AIScannerScreen(),
      EducationScreen(),
      ProfileScreen(),
    ];

    final isCameraActive = appState.currentTab == 2;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: KeyedSubtree(
          key: ValueKey<int>(appState.currentTab),
          child: screens[appState.currentTab],
        ),
      ),
      bottomNavigationBar: SafeArea(
        bottom: true,
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            color: AppTheme.surfaceContainerLowest,
            border: Border(
              top: BorderSide(color: AppTheme.outlineVariant, width: 1),
            ),
            boxShadow: [AppTheme.cardShadow],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Main 5-Button Tab Bar Container
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Tab 0: Beranda
                    Expanded(
                      child: _buildNavTab(
                        context: context,
                        appState: appState,
                        index: 0,
                        icon: Icons.home_rounded,
                        label: 'Beranda',
                        semanticLabel: 'Tab Beranda',
                      ),
                    ),

                    // Tab 1: Laporan
                    Expanded(
                      child: _buildNavTab(
                        context: context,
                        appState: appState,
                        index: 1,
                        icon: Icons.analytics_rounded,
                        label: 'Laporan',
                        semanticLabel: 'Tab Laporan',
                      ),
                    ),

                    // Center Placeholder Space for Floating Camera FAB Button (Tab 2)
                    const Expanded(
                      child: SizedBox(height: 52),
                    ),

                    // Tab 3: Resep & Edukasi
                    Expanded(
                      child: _buildNavTab(
                        context: context,
                        appState: appState,
                        index: 3,
                        icon: Icons.menu_book_rounded,
                        label: 'Edukasi',
                        semanticLabel: 'Tab Resep dan Edukasi',
                      ),
                    ),

                    // Tab 4: Profil
                    Expanded(
                      child: _buildNavTab(
                        context: context,
                        appState: appState,
                        index: 4,
                        icon: Icons.person_rounded,
                        label: 'Profil',
                        semanticLabel: 'Tab Profil',
                      ),
                    ),
                  ],
                ),
              ),

              // PROMINENT FLOATING CIRCULAR CAMERA FAB BUTTON (CENTER TAB 2)
              Positioned(
                top: -18,
                child: Semantics(
                  button: true,
                  label: 'Tombol Pindai Makanan dengan Kamera AI',
                  child: GestureDetector(
                    onTap: () => appState.setTab(2),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: isCameraActive
                              ? [const Color(0xFF5A6237), const Color(0xFF41431B)]
                              : [const Color(0xFF2B2D07), const Color(0xFF41431B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2B2D07)
                                .withValues(alpha: isCameraActive ? 0.5 : 0.35),
                            blurRadius: isCameraActive ? 18 : 12,
                            spreadRadius: isCameraActive ? 3 : 1,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: isCameraActive
                              ? AppTheme.secondaryContainer
                              : AppTheme.background,
                          width: 3.5,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.photo_camera_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavTab({
    required BuildContext context,
    required AppState appState,
    required int index,
    required IconData icon,
    required String label,
    required String semanticLabel,
  }) {
    final isActive = appState.currentTab == index;

    return Semantics(
      button: true,
      label: '$semanticLabel${isActive ? ", aktif" : ""}',
      child: InkWell(
        onTap: () => appState.setTab(index),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: isActive
                      ? AppTheme.onPrimaryContainer
                      : AppTheme.onSurfaceVariant,
                  size: 22,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: isActive
                        ? AppTheme.primary
                        : AppTheme.onSurfaceVariant,
                    fontWeight:
                        isActive ? FontWeight.bold : FontWeight.w500,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
