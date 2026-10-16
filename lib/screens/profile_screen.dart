import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart';
import '../providers/app_state.dart';
import '../providers/notification_settings_provider.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import 'notification_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isEditingName = false;
  bool _isUploadingPhoto = false;
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _startEditName(String currentName) {
    setState(() {
      _nameController.text = currentName;
      _isEditingName = true;
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      _nameFocusNode.requestFocus();
    });
  }

  void _saveName() {
    final newName = _nameController.text.trim();
    if (newName.isNotEmpty) {
      context.read<AppState>().updateDisplayName(newName);
    }
    setState(() {
      _isEditingName = false;
    });
  }

  void _cancelEditName() {
    setState(() {
      _isEditingName = false;
    });
  }

  Future<void> _pickProfileImage() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (file == null) return;

      setState(() {
        _isUploadingPhoto = true;
      });

      final Uint8List imageBytes = await file.readAsBytes();
      final url = await SupabaseService.uploadProfileImage(imageBytes);

      if (url != null && mounted) {
        context.read<AppState>().updateProfileImageUrl(url);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto profil berhasil diperbarui!'),
            backgroundColor: AppTheme.secondary,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengunggah foto profil. Silakan coba lagi.'),
            backgroundColor: AppTheme.alertDanger,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.alertDanger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingPhoto = false;
        });
      }
    }
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: AppTheme.surfaceContainerLowest,
        title: Semantics(
          header: true,
          child: const Row(
            children: [
              Icon(Icons.logout_rounded, color: AppTheme.alertDanger, size: 24),
              SizedBox(width: 10),
              Text(
                'Keluar dari Akun?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppTheme.alertDanger,
                ),
              ),
            ],
          ),
        ),
        content: const Text(
          'Anda akan keluar dari akun GlukoLens AI. Data Anda tetap tersimpan dan dapat diakses saat login kembali.',
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        actions: [
          Semantics(
            button: true,
            label: 'Batal keluar',
            child: TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'BATAL',
                style: TextStyle(
                  color: AppTheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: 'Konfirmasi keluar dari akun',
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                context.read<AppState>().logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.alertDanger,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text(
                'YA, KELUAR',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final profile = appState.userProfile;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        titleSpacing: 20,
        toolbarHeight: 64,
        title: Semantics(
          header: true,
          child: Text(
            'Profil Saya',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
          ),
        ),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Profile Header Card with Avatar & Name ──
                  _buildProfileHeaderCard(profile),

                  const SizedBox(height: 20),

                  // ── Medical Summary Card ──
                  if (profile != null) _buildMedicalSummaryCard(profile),

                  const SizedBox(height: 20),

                  // ── Account Info Card ──
                  _buildAccountInfoCard(profile),

                  const SizedBox(height: 20),

                  // ── Quick Health Stats Card ──
                  if (profile != null) _buildHealthStatsCard(profile),

                  const SizedBox(height: 20),

                  // ── Notification Settings Card ──
                  _buildNotificationSettingsCard(),

                  const SizedBox(height: 20),

                  // ── Security Card ──
                  _buildSecurityCard(),

                  const SizedBox(height: 28),

                  // ── Logout Button ──
                  _buildLogoutButton(),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Profile Header: Avatar + Name + Email
  Widget _buildProfileHeaderCard(UserProfile? profile) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [AppTheme.cardShadow],
      ),
      child: Column(
        children: [
          // Profile Image with Tap-to-Change
          Semantics(
            button: true,
            label: 'Foto profil. Ketuk untuk mengganti foto profil Anda.',
            child: GestureDetector(
              onTap: _isUploadingPhoto ? null : _pickProfileImage,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.secondaryContainer,
                      border: Border.all(
                        color: AppTheme.primaryContainer,
                        width: 3,
                      ),
                      boxShadow: const [AppTheme.cardShadow],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: _isUploadingPhoto
                          ? const Center(
                              child: SizedBox(
                                width: 32,
                                height: 32,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: AppTheme.primary,
                                ),
                              ),
                            )
                          : profile?.profileImageUrl != null
                              ? Image.network(
                                  profile!.profileImageUrl!,
                                  fit: BoxFit.cover,
                                  width: 100,
                                  height: 100,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _buildDefaultAvatar(profile.name),
                                )
                              : _buildDefaultAvatar(
                                  profile?.name ?? 'P'),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.surfaceContainerLowest,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Name Display/Edit
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SizeTransition(
                sizeFactor: animation,
                child: child,
              ),
            ),
            child: _isEditingName
                ? _buildNameEditField()
                : _buildNameDisplay(profile),
          ),

          const SizedBox(height: 4),

          // Email
          Semantics(
            label: 'Alamat email: ${profile?.email ?? "Tidak tersedia"}',
            child: Text(
              profile?.email ?? 'email@tidak-tersedia.com',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.onSurfaceVariant,
                    fontSize: 14,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar(String name) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'P';
    return Container(
      width: 100,
      height: 100,
      color: AppTheme.secondaryContainer,
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildNameDisplay(UserProfile? profile) {
    return Row(
      key: const ValueKey('name_display'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Semantics(
            label: 'Nama pengguna: ${profile?.name ?? "Pengguna"}',
            child: Text(
              profile?.name ?? 'Pengguna',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: 'Ubah nama pengguna',
          child: InkWell(
            onTap: () => _startEditName(profile?.name ?? 'Pengguna'),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.edit_rounded,
                size: 16,
                color: AppTheme.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNameEditField() {
    return Row(
      key: const ValueKey('name_edit'),
      children: [
        Expanded(
          child: Semantics(
            textField: true,
            label: 'Masukkan nama baru Anda',
            child: TextField(
              controller: _nameController,
              focusNode: _nameFocusNode,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                filled: true,
                fillColor: AppTheme.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide:
                      const BorderSide(color: AppTheme.primary, width: 1.5),
                ),
              ),
              onSubmitted: (_) => _saveName(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: 'Simpan nama baru',
          child: IconButton(
            onPressed: _saveName,
            icon: const Icon(Icons.check_circle_rounded,
                color: AppTheme.secondary, size: 28),
          ),
        ),
        Semantics(
          button: true,
          label: 'Batal mengubah nama',
          child: IconButton(
            onPressed: _cancelEditName,
            icon: const Icon(Icons.cancel_rounded,
                color: AppTheme.outline, size: 28),
          ),
        ),
      ],
    );
  }

  /// Medical Summary: Diabetes type, sugar limit, risk level
  Widget _buildMedicalSummaryCard(UserProfile profile) {
    final sugarLimit = profile.effectiveSugarLimitGrams;
    final diabetesLabel = profile.hasDiagnosedDiabetes
        ? profile.diabetesType.displayName
        : 'Belum Didiagnosis (Skrining FINDRISC)';
    final riskLabel = profile.hasDiagnosedDiabetes
        ? 'Pasien Terdiagnosis'
        : profile.findriscRiskLevel.label;

    return Semantics(
      label: 'Ringkasan medis. Tipe diabetes: $diabetesLabel. Batas gula harian: ${sugarLimit.toStringAsFixed(1)} gram.',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [AppTheme.cardShadow],
          border: Border.all(color: AppTheme.primaryContainer, width: 1.5),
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
                    Icons.medical_information_rounded,
                    color: AppTheme.onPrimaryContainer,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Ringkasan Medis',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              icon: Icons.local_hospital_rounded,
              label: 'Status Diabetes',
              value: diabetesLabel,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.speed_rounded,
              label: 'Batas Gula Harian',
              value: '${sugarLimit.toStringAsFixed(1)}g / hari',
              valueColor: AppTheme.primary,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.assessment_rounded,
              label: 'Level Risiko',
              value: riskLabel,
            ),
            if (profile.isSmoker) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                icon: Icons.smoking_rooms_rounded,
                label: 'Status Merokok',
                value: profile.smokingStatus.displayName,
                valueColor: AppTheme.alertDanger,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppTheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: valueColor ?? AppTheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Account Info Card
  Widget _buildAccountInfoCard(UserProfile? profile) {
    return Semantics(
      label: 'Informasi akun',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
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
                    color: AppTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppTheme.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Informasi Akun',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              icon: Icons.email_rounded,
              label: 'Email',
              value: profile?.email ?? '-',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.calendar_today_rounded,
              label: 'Bergabung Sejak',
              value: _formatDate(profile?.createdAt),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.badge_rounded,
              label: 'ID Pengguna',
              value: _truncateId(profile?.id),
            ),
          ],
        ),
      ),
    );
  }

  /// Health Stats Card: BMI, Weight, Height
  Widget _buildHealthStatsCard(UserProfile profile) {
    return Semantics(
      label: 'Statistik kesehatan. BMI: ${profile.bmi.toStringAsFixed(1)}. Berat badan: ${profile.weightKg.toInt()} kilogram. Tinggi badan: ${profile.heightCm.toInt()} sentimeter.',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [AppTheme.cardShadow],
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
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.monitor_heart_rounded,
                        color: AppTheme.onSecondaryContainer,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Statistik Tubuh',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
                IconButton(
                  icon: const Icon(Icons.edit_rounded, color: AppTheme.primary, size: 20),
                  tooltip: 'Update Statistik Tubuh',
                  onPressed: () => _showEditBodyStatsDialog(profile),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStatBadge(
                  label: 'BMI',
                  value: profile.bmi.toStringAsFixed(1),
                  subtitle: profile.bmiCategory,
                ),
                const SizedBox(width: 12),
                _buildStatBadge(
                  label: 'Berat',
                  value: '${profile.weightKg.toInt()} kg',
                  subtitle: '',
                ),
                const SizedBox(width: 12),
                _buildStatBadge(
                  label: 'Tinggi',
                  value: '${profile.heightCm.toInt()} cm',
                  subtitle: '',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Notification Settings Card — shows schedule at a glance & navigates to full settings
  Widget _buildNotificationSettingsCard() {
    final notifProvider = context.watch<NotificationSettingsProvider>();
    final settings = notifProvider.settings;

    String _fmt(int h, int m) =>
        '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

    final breakfastLabel = settings.breakfastEnabled
        ? '🍳 Sarapan — notif ${_fmt(settings.breakfastNotifTime.hour, settings.breakfastNotifTime.minute)}'
        : '🍳 Sarapan — Nonaktif';
    final lunchLabel = settings.lunchEnabled
        ? '🍱 Siang — notif ${_fmt(settings.lunchNotifTime.hour, settings.lunchNotifTime.minute)}'
        : '🍱 Siang — Nonaktif';
    final dinnerLabel = settings.dinnerEnabled
        ? '🍽️ Malam — notif ${_fmt(settings.dinnerNotifTime.hour, settings.dinnerNotifTime.minute)}'
        : '🍽️ Malam — Nonaktif';
    final streakLabel = settings.streakReminderEnabled
        ? '🔥 Streak — ${_fmt(settings.streakReminderTime.hour, settings.streakReminderTime.minute)}'
        : '🔥 Streak — Nonaktif';

    return Semantics(
      button: true,
      label: 'Pengaturan notifikasi. Ketuk untuk mengubah jadwal pengingat.',
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const NotificationSettingsScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [AppTheme.cardShadow],
            border: Border.all(color: AppTheme.primaryContainer, width: 1.5),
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
                      Icons.notifications_active_rounded,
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
                          'Pengaturan Pengingat',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary,
                              ),
                        ),
                        const Text(
                          'Jadwal notifikasi scan & streak harian',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppTheme.onSurfaceVariant, size: 24),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: AppTheme.outlineVariant, height: 1),
              const SizedBox(height: 12),
              _buildNotifScheduleChip(breakfastLabel, settings.breakfastEnabled),
              const SizedBox(height: 6),
              _buildNotifScheduleChip(lunchLabel, settings.lunchEnabled),
              const SizedBox(height: 6),
              _buildNotifScheduleChip(dinnerLabel, settings.dinnerEnabled),
              const SizedBox(height: 6),
              _buildNotifScheduleChip(streakLabel, settings.streakReminderEnabled),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotifScheduleChip(String label, bool active) {
    return Row(
      children: [
        Icon(
          active ? Icons.circle : Icons.circle_outlined,
          size: 8,
          color: active ? AppTheme.secondary : AppTheme.outlineVariant,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: active ? AppTheme.onSurface : AppTheme.onSurfaceVariant,
            fontWeight: active ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildSecurityCard() {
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.security_rounded,
                  color: AppTheme.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Keamanan Akun',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _showChangePasswordDialog,
            icon: const Icon(Icons.lock_reset_rounded, size: 20),
            label: const Text('Ganti Kata Sandi', style: TextStyle(fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              side: const BorderSide(color: AppTheme.primary, width: 1.5),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditBodyStatsDialog(UserProfile profile) {
    final weightCtrl = TextEditingController(text: profile.weightKg.toStringAsFixed(0));
    final heightCtrl = TextEditingController(text: profile.heightCm.toStringAsFixed(0));
    final waistCtrl = TextEditingController(text: profile.waistCircumferenceCm.toStringAsFixed(0));
    ActivityLevel selectedActivity = profile.activityLevel;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: AppTheme.surfaceContainerLowest,
          title: const Row(
            children: [
              Icon(Icons.monitor_heart_rounded, color: AppTheme.primary, size: 24),
              SizedBox(width: 8),
              Text(
                'Update Statistik Tubuh',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppTheme.primary),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: weightCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Berat Badan (kg)',
                    prefixIcon: const Icon(Icons.scale_rounded, color: AppTheme.primary, size: 20),
                    filled: true,
                    fillColor: AppTheme.surfaceContainerLow,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: heightCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Tinggi Badan (cm)',
                    prefixIcon: const Icon(Icons.height_rounded, color: AppTheme.primary, size: 20),
                    filled: true,
                    fillColor: AppTheme.surfaceContainerLow,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: waistCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Lingkar Pinggang (cm)',
                    prefixIcon: const Icon(Icons.straighten_rounded, color: AppTheme.primary, size: 20),
                    filled: true,
                    fillColor: AppTheme.surfaceContainerLow,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Tingkat Aktivitas Fisik:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.onSurfaceVariant)),
                const SizedBox(height: 6),
                DropdownButtonFormField<ActivityLevel>(
                  initialValue: selectedActivity,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppTheme.surfaceContainerLow,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  isExpanded: true,
                  items: ActivityLevel.values.map((a) {
                    return DropdownMenuItem(
                      value: a,
                      child: Text(a.displayName, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedActivity = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('BATAL', style: TextStyle(color: AppTheme.onSurfaceVariant)),
            ),
            ElevatedButton(
              onPressed: () {
                final w = double.tryParse(weightCtrl.text) ?? profile.weightKg;
                final h = double.tryParse(heightCtrl.text) ?? profile.heightCm;
                final waist = double.tryParse(waistCtrl.text) ?? profile.waistCircumferenceCm;

                context.read<AppState>().updateBodyStats(
                      weightKg: w,
                      heightCm: h,
                      waistCircumferenceCm: waist,
                      activityLevel: selectedActivity,
                    );

                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Statistik tubuh berhasil diperbarui!'),
                    backgroundColor: AppTheme.secondary,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: const Text('SIMPAN'),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog() {
    final pwdCtrl = TextEditingController();
    final confirmPwdCtrl = TextEditingController();
    bool obscureNew = true;
    bool obscureConfirm = true;
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: AppTheme.surfaceContainerLowest,
          title: const Row(
            children: [
              Icon(Icons.lock_reset_rounded, color: AppTheme.primary, size: 24),
              SizedBox(width: 8),
              Text(
                'Ganti Kata Sandi',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primary),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: pwdCtrl,
                  obscureText: obscureNew,
                  decoration: InputDecoration(
                    labelText: 'Kata Sandi Baru',
                    prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primary, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(obscureNew ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: AppTheme.onSurfaceVariant),
                      onPressed: () => setDialogState(() => obscureNew = !obscureNew),
                    ),
                    filled: true,
                    fillColor: AppTheme.surfaceContainerLow,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmPwdCtrl,
                  obscureText: obscureConfirm,
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi Kata Sandi Baru',
                    prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primary, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(obscureConfirm ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: AppTheme.onSurfaceVariant),
                      onPressed: () => setDialogState(() => obscureConfirm = !obscureConfirm),
                    ),
                    filled: true,
                    fillColor: AppTheme.surfaceContainerLow,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.of(ctx).pop(),
              child: const Text('BATAL', style: TextStyle(color: AppTheme.onSurfaceVariant)),
            ),
            ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      final newPwd = pwdCtrl.text.trim();
                      final confirmPwd = confirmPwdCtrl.text.trim();

                      if (newPwd.length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Kata sandi minimal 6 karakter.'), backgroundColor: AppTheme.alertDanger),
                        );
                        return;
                      }

                      if (newPwd != confirmPwd) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Konfirmasi kata sandi tidak cocok.'), backgroundColor: AppTheme.alertDanger),
                        );
                        return;
                      }

                      setDialogState(() => isSubmitting = true);

                      try {
                        final messenger = ScaffoldMessenger.of(context);
                        await SupabaseService.changePassword(newPwd);
                        if (ctx.mounted) {
                          Navigator.of(ctx).pop();
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Kata sandi berhasil diperbarui!'),
                              backgroundColor: AppTheme.secondary,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          setDialogState(() => isSubmitting = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Gagal mengganti kata sandi: $e'), backgroundColor: AppTheme.alertDanger),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: isSubmitting
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('GANTI KATA SANDI'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBadge({
    required String label,
    required String value,
    required String subtitle,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Logout Button
  Widget _buildLogoutButton() {
    return Semantics(
      button: true,
      label: 'Tombol keluar dari akun GlukoLens',
      child: OutlinedButton.icon(
        onPressed: _showLogoutConfirmation,
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: const Text(
          'Keluar dari Akun',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.alertDanger,
          side: const BorderSide(color: AppTheme.alertDanger, width: 1.5),
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(27),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _truncateId(String? id) {
    if (id == null || id.isEmpty) return '-';
    if (id.length <= 12) return id;
    return '${id.substring(0, 8)}...${id.substring(id.length - 4)}';
  }
}
