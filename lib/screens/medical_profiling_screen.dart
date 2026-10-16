import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class MedicalProfilingScreen extends StatefulWidget {
  const MedicalProfilingScreen({super.key});

  @override
  State<MedicalProfilingScreen> createState() => _MedicalProfilingScreenState();
}

class _MedicalProfilingScreenState extends State<MedicalProfilingScreen> {
  int _currentStep = 0; // 0: Q1 Branching, 1: Flow A/B, 2: Smoking, 3: Summary Result

  // Q1 Branching Answer
  bool? _hasDiagnosedDiabetes;

  // Flow A State (Diagnosed Patients)
  DiabetesType _selectedDiabetesType = DiabetesType.type2;
  final TextEditingController _gdpController = TextEditingController(text: '110');
  final bool _isUnknownGdp = false;
  final bool _takesInsulinOrMedication = false;

  // Flow B State & General Parameters
  int _ageYears = 35;
  final TextEditingController _heightController = TextEditingController(text: '168');
  final TextEditingController _weightController = TextEditingController(text: '68');
  double _waistCm = 82.0;
  bool _isUnknownWaist = false;
  final bool _isMale = true;
  ActivityLevel _activityLevel = ActivityLevel.moderate;
  bool _hasHypertensionMedication = false;
  bool _hasHighBloodSugarHistory = false;
  String _familyDiabetesHistory = 'none'; // 'none', 'secondary', 'primary'
  final List<String> _selectedComorbidities = [];

  // Smoking Profile & Cessation Goal
  SmokingStatus _smokingStatus = SmokingStatus.nonSmoker;
  int _dailyCigarettesCount = 10;
  int _targetCigarettesLimit = 5;

  @override
  void dispose() {
    _gdpController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _nextStep() {
    setState(() {
      _currentStep++;
    });
  }

  void _prevStep() {
    setState(() {
      if (_currentStep > 0) _currentStep--;
    });
  }

  void _submitProfile() {
    final height = double.tryParse(_heightController.text) ?? 168.0;
    final weight = double.tryParse(_weightController.text) ?? 68.0;

    final appState = context.read<AppState>();
    final currentUser = appState.userProfile;

    final profile = UserProfile(
      id: currentUser?.id ?? 'usr_001',
      email: currentUser?.email ?? 'user@glukolens.id',
      name: currentUser?.name ?? 'Pengguna',
      profileImageUrl: currentUser?.profileImageUrl,
      hasDiagnosedDiabetes: _hasDiagnosedDiabetes ?? false,
      diabetesType: (_hasDiagnosedDiabetes ?? false)
          ? _selectedDiabetesType
          : DiabetesType.none,
      gdpOrHba1cValue: _isUnknownGdp ? null : _gdpController.text,
      isUnknownGdp: _isUnknownGdp,
      takesInsulinOrMedication: _takesInsulinOrMedication,
      ageYears: _ageYears,
      heightCm: height,
      weightKg: weight,
      waistCircumferenceCm: _waistCm,
      isUnknownWaist: _isUnknownWaist,
      isMale: _isMale,
      activityLevel: _activityLevel,
      hasHypertensionMedication: _hasHypertensionMedication,
      hasHighBloodSugarHistory: _hasHighBloodSugarHistory,
      familyDiabetesHistory: _familyDiabetesHistory,
      comorbidities: _selectedComorbidities,
      smokingStatus: _smokingStatus,
      dailyCigarettesCount:
          _smokingStatus == SmokingStatus.nonSmoker ? 0 : _dailyCigarettesCount,
      targetCigarettesLimit: _smokingStatus == SmokingStatus.nonSmoker
          ? 0
          : _targetCigarettesLimit,
    );

    appState.saveFullMedicalProfile(profile);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            if (_currentStep > 0)
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded,
                    color: AppTheme.primary),
                onPressed: _prevStep,
              ),
            Expanded(
              child: Text(
                'GlukoLens Profil Medis',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress Bar
              Row(
                children: List.generate(4, (index) {
                  return Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: index <= _currentStep
                            ? AppTheme.primary
                            : AppTheme.outlineVariant,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),

              _buildStepContent(),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep0Q1Branching();
      case 1:
        return _hasDiagnosedDiabetes == true
            ? _buildStep1AFlowA()
            : _buildStep1BFlowB();
      case 2:
        return _buildStep2SmokingProfile();
      case 3:
        return _buildStep3SummaryResult();
      default:
        return _buildStep0Q1Branching();
    }
  }

  /// Step 0: Q1 Branching Question
  Widget _buildStep0Q1Branching() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Langkah 1 dari 4: Diagnosis Awal',
            style: TextStyle(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Apakah Anda pernah didiagnosis mengidap Diabetes oleh dokter?',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
                height: 1.3,
              ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Jawaban Anda menentukan algoritma medis GlukoLens (Profil Pasien Klinis PERKENI atau Skrining Risiko FINDRISC WHO).',
          style: TextStyle(fontSize: 13, color: AppTheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),

        // Option 1: YA, SUDAH DIDIAGNOSIS
        InkWell(
          onTap: () {
            setState(() {
              _hasDiagnosedDiabetes = true;
            });
            _nextStep();
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [AppTheme.cardShadow],
              border: Border.all(
                color: _hasDiagnosedDiabetes == true
                    ? AppTheme.primary
                    : AppTheme.outlineVariant,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: AppTheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.local_hospital_rounded,
                      color: AppTheme.onSecondaryContainer, size: 26),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ya, Sudah Didiagnosis',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Alur A: Profil Tipe Diabetes, GDP/HbA1c, & Rumus BMR PERKENI.',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded,
                    color: AppTheme.primary, size: 16),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // Option 2: BELUM PERNAH / TIDAK TAHU
        InkWell(
          onTap: () {
            setState(() {
              _hasDiagnosedDiabetes = false;
            });
            _nextStep();
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [AppTheme.cardShadow],
              border: Border.all(
                color: _hasDiagnosedDiabetes == false
                    ? AppTheme.primary
                    : AppTheme.outlineVariant,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: AppTheme.surfaceContainerLow,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.health_and_safety_rounded,
                      color: AppTheme.primary, size: 26),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Belum Pernah / Tidak Tahu',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Alur B: Skrining Risiko Diabetes FINDRISC (WHO Standard).',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded,
                    color: AppTheme.primary, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Step 1A: Alur A (Pasien Terdiagnosis Diabetes)
  Widget _buildStep1AFlowA() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'ALUR A: PROFILING PASIEN DIABETES',
            style: TextStyle(
              color: AppTheme.onSecondaryContainer,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Rekam Medis & Tipe Diabetes',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
        ),
        const SizedBox(height: 16),

        // Diabetes Type Selection
        const Text(
          'Tipe Diabetes yang Didiagnosis Dokter:',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        ...[
          DiabetesType.type1,
          DiabetesType.type2,
          DiabetesType.gestational,
        ].map((type) {
          final isSelected = _selectedDiabetesType == type;
          return InkWell(
            onTap: () {
              setState(() {
                _selectedDiabetesType = type;
              });
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.surfaceContainerLowest
                    : AppTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.primary
                      : AppTheme.outlineVariant,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: isSelected ? AppTheme.primary : AppTheme.outline,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          type.displayName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          type.description,
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 16),

        // Shared Medical Parameters (Usia, TB/BB, Aktivitas)
        _buildSharedMedicalInputs(),

        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _nextStep,
          child: const Text('LANJUTKAN KE METODE & HASIL'),
        ),
      ],
    );
  }

  /// Step 1B: Alur B (Skrining Risiko FINDRISC WHO)
  Widget _buildStep1BFlowB() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'ALUR B: SKRINING RISIKO FINDRISC (WHO)',
            style: TextStyle(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Faktor Risiko Medis Diabetes',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
        ),
        const SizedBox(height: 16),

        _buildSharedMedicalInputs(),

        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _nextStep,
          child: const Text('LANJUTKAN KE STATUS MEROKOK & HASIL'),
        ),
      ],
    );
  }

  /// Shared Medical Inputs Form (Usia, TB/BB, Lingkar Pinggang, Aktivitas, Komorbid)
  Widget _buildSharedMedicalInputs() {
    final currentBmi = UserProfile(
      id: 'temp',
      email: '',
      name: '',
      hasDiagnosedDiabetes: false,
      heightCm: double.tryParse(_heightController.text) ?? 168.0,
      weightKg: double.tryParse(_weightController.text) ?? 68.0,
    ).bmi;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. KELOMPOK USIA (FIXED UI: ANGKA USIA SEKARANG TAMPIL JELAS TANPA TERTUTUP)
        const Text('1. Kelompok Usia Anda (Tahun):',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [AppTheme.cardShadow],
          ),
          child: Row(
            children: [
              _buildAgeSegmentButton(35, '< 45 Thn'),
              const SizedBox(width: 6),
              _buildAgeSegmentButton(50, '45-54'),
              const SizedBox(width: 6),
              _buildAgeSegmentButton(60, '55-64'),
              const SizedBox(width: 6),
              _buildAgeSegmentButton(68, '> 64 Thn'),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // 2. TB & BB (BMI)
        const Text('2. Tinggi & Berat Badan (Kalkulator BMI PERKENI):',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _heightController,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 14),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Tinggi (cm)',
                  filled: true,
                  fillColor: AppTheme.surfaceContainerLowest,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 14),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Berat (kg)',
                  filled: true,
                  fillColor: AppTheme.surfaceContainerLowest,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.calculate_rounded,
                  color: AppTheme.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                'BMI Anda: ${currentBmi.toStringAsFixed(1)} kg/m²',
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                    fontSize: 12),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // 3. LINGKAR PERUT / PINGGANG (WITH UNKNOWN CHECKBOX)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('3. Lingkar Perut / Pinggang:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            Text(
              _isUnknownWaist
                  ? 'Estimasi Medis'
                  : '${_waistCm.toInt()} cm',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                  fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 4),

        if (!_isUnknownWaist)
          Slider(
            value: _waistCm,
            min: 50,
            max: 140,
            activeColor: AppTheme.primary,
            onChanged: (val) {
              setState(() {
                _waistCm = val;
              });
            },
          ),

        Row(
          children: [
            Checkbox(
              value: _isUnknownWaist,
              activeColor: AppTheme.primary,
              onChanged: (val) {
                setState(() {
                  _isUnknownWaist = val ?? false;
                });
              },
            ),
            const Text(
              'Saya tidak tahu / lupa lingkar pinggang saya',
              style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant),
            ),
          ],
        ),

        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [AppTheme.cardShadow],
          ),
          child: Row(
            children: [
              const Icon(Icons.accessibility_new_rounded,
                  color: AppTheme.secondary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _isUnknownWaist
                      ? 'Sistem menggunakan kalkulasi antropometri medis (TB/BB) untuk estimasi lingkar perut.'
                      : (_isMale
                          ? 'Standar Asia Pria: > 90 cm menandakan risiko lemak visceral.'
                          : 'Standar Asia Wanita: > 80 cm menandakan risiko lemak visceral.'),
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // 4. AKTIVITAS FISIK RUTIN (3 TINGKAT: RINGAN, SEDANG, BERAT)
        const Text('4. Tingkat Aktivitas Fisik Rutin Harian:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        ...ActivityLevel.values.map((lvl) {
          final isSelected = _activityLevel == lvl;
          return InkWell(
            onTap: () {
              setState(() {
                _activityLevel = lvl;
              });
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.surfaceContainerLowest
                    : AppTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.primary
                      : AppTheme.outlineVariant,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: isSelected ? AppTheme.primary : AppTheme.outline,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lvl.displayName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lvl.description,
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 16),

        // 5. RIWAYAT OBAT & KELUARGA
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Riwayat Obat Darah Tinggi',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: const Text(
                    'Pernah/sedang minum obat hipertensi rutin?',
                    style: TextStyle(fontSize: 11)),
                value: _hasHypertensionMedication,
                activeTrackColor: AppTheme.primary,
                onChanged: (val) {
                  setState(() {
                    _hasHypertensionMedication = val;
                  });
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Pernah Ditemukan Gula Darah Tinggi',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: const Text('Misal saat tes MCU / pemeriksaan rutin',
                    style: TextStyle(fontSize: 11)),
                value: _hasHighBloodSugarHistory,
                activeTrackColor: AppTheme.primary,
                onChanged: (val) {
                  setState(() {
                    _hasHighBloodSugarHistory = val;
                  });
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 6. RIWAYAT KELUARGA
        const Text('6. Riwayat Diabetes di Keluarga Inti:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _familyDiabetesHistory,
          style: const TextStyle(fontSize: 13, color: AppTheme.onSurface),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppTheme.surfaceContainerLowest,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
          items: const [
            DropdownMenuItem(
                value: 'none', child: Text('Tidak ada riwayat keluarga')),
            DropdownMenuItem(
                value: 'secondary',
                child: Text('Ada: Paman / Bibi / Kakek / Nenek')),
            DropdownMenuItem(
                value: 'primary',
                child: Text('Ada: Orang Tua / Saudara Kandung')),
          ],
          onChanged: (val) {
            if (val != null) {
              setState(() {
                _familyDiabetesHistory = val;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildAgeSegmentButton(int ageValue, String label) {
    final isSelected = _ageYears == ageValue;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _ageYears = ageValue;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color:
                isSelected ? AppTheme.primary : AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.onSurface,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Step 2: Kebiasaan Merokok & Target
  Widget _buildStep2SmokingProfile() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.alertDangerBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Langkah 3 dari 4: Merokok & Sensitivitas Insulin',
            style: TextStyle(
              color: AppTheme.alertDanger,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Kebiasaan Merokok Harian',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Studi Medis CDC & ADA: Nikotin memicu peradangan vaskular dan mengurangi sensitivitas insulin sebesar 15%.',
          style: TextStyle(
              fontSize: 12, color: AppTheme.onSurfaceVariant, height: 1.4),
        ),
        const SizedBox(height: 16),

        // Smoking Status Options (Fixed Layout, No Text Overflows)
        ...SmokingStatus.values.map((status) {
          final isSelected = _smokingStatus == status;
          return InkWell(
            onTap: () {
              setState(() {
                _smokingStatus = status;
              });
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.surfaceContainerLowest
                    : AppTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.alertDanger
                      : AppTheme.outlineVariant,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color:
                        isSelected ? AppTheme.alertDanger : AppTheme.outline,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      status.displayName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isSelected
                            ? AppTheme.alertDanger
                            : AppTheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        if (_smokingStatus != SmokingStatus.nonSmoker) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [AppTheme.cardShadow],
              border: Border.all(color: AppTheme.alertDangerBg, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.smoking_rooms_rounded,
                        color: AppTheme.alertDanger, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Target Pengurangan Rokok',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppTheme.alertDanger),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Rokok Saat Ini:',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    Text('$_dailyCigarettesCount Batang/Hari',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primary,
                            fontSize: 13)),
                  ],
                ),
                Slider(
                  value: _dailyCigarettesCount.toDouble(),
                  min: 1,
                  max: 40,
                  activeColor: AppTheme.alertDanger,
                  onChanged: (val) {
                    setState(() {
                      _dailyCigarettesCount = val.toInt();
                      if (_targetCigarettesLimit > _dailyCigarettesCount) {
                        _targetCigarettesLimit = _dailyCigarettesCount;
                      }
                    });
                  },
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Target Batas Maksimal:',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    Text('$_targetCigarettesLimit Batang/Hari',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.secondary,
                            fontSize: 13)),
                  ],
                ),
                Slider(
                  value: _targetCigarettesLimit.toDouble(),
                  min: 0,
                  max: _dailyCigarettesCount.toDouble(),
                  activeColor: AppTheme.secondary,
                  onChanged: (val) {
                    setState(() {
                      _targetCigarettesLimit = val.toInt();
                    });
                  },
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _nextStep,
          child: const Text('LIHAT EVALUASI AI & HASIL RUMUS MEDIS'),
        ),
      ],
    );
  }

  /// Step 3: Summary Result & Medically Valid Formulas
  Widget _buildStep3SummaryResult() {
    final tempProfile = UserProfile(
      id: 'temp',
      email: '',
      name: '',
      hasDiagnosedDiabetes: _hasDiagnosedDiabetes ?? false,
      diabetesType: (_hasDiagnosedDiabetes ?? false)
          ? _selectedDiabetesType
          : DiabetesType.none,
      ageYears: _ageYears,
      heightCm: double.tryParse(_heightController.text) ?? 168.0,
      weightKg: double.tryParse(_weightController.text) ?? 68.0,
      waistCircumferenceCm: _waistCm,
      isUnknownWaist: _isUnknownWaist,
      isMale: _isMale,
      activityLevel: _activityLevel,
      hasHypertensionMedication: _hasHypertensionMedication,
      hasHighBloodSugarHistory: _hasHighBloodSugarHistory,
      familyDiabetesHistory: _familyDiabetesHistory,
      smokingStatus: _smokingStatus,
      dailyCigarettesCount: _dailyCigarettesCount,
      targetCigarettesLimit: _targetCigarettesLimit,
    );

    final sugarLimit = tempProfile.effectiveSugarLimitGrams;
    final bmr = tempProfile.bmrCalories;
    final tdee = tempProfile.tdeeCalories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Langkah 4 dari 4: Hasil Formulasi Medis',
            style: TextStyle(
                color: AppTheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
                fontSize: 11),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Hasil Evaluasi Klinis GlukoLens',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
        ),
        const SizedBox(height: 16),

        // WHO & PERKENI Sugar Limit Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [AppTheme.cardShadow],
            border: Border.all(color: AppTheme.primaryContainer, width: 2),
          ),
          child: Column(
            children: [
              Text(
                'BATAS MAKSIMAL GULA HARIAN',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    sugarLimit.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary),
                  ),
                  const SizedBox(width: 4),
                  Text('g / hari',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Formulasi Klinis: Kalori Basal (BMR) = ${bmr.toInt()} kkal, TDEE Total = ${tdee.toInt()} kkal/hari. Batas Gula = 5% TDEE.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.onSurface, height: 1.4),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Citation Box for Medical Sources
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [AppTheme.cardShadow],
            border: Border.all(color: AppTheme.secondaryContainer),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.verified_rounded,
                      color: AppTheme.secondary, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Landasan Ilmiah & Sumber Kedokteran Valid:',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: AppTheme.primary),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                tempProfile.medicalFormulaSources,
                style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.onSurfaceVariant,
                    height: 1.4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        ElevatedButton.icon(
          onPressed: _submitProfile,
          icon: const Icon(Icons.check_circle_rounded),
          label: const Text('MULAI PEMANTAUAN GLUKOLENS'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 54),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
          ),
        ),
      ],
    );
  }
}
