import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/meal_entry.dart';
import '../providers/app_state.dart';
import '../services/gemini_service.dart';
import '../theme/app_theme.dart';
import 'analysis_result_screen.dart';

class AIScannerScreen extends StatefulWidget {
  const AIScannerScreen({super.key});

  @override
  State<AIScannerScreen> createState() => _AIScannerScreenState();
}

class _AIScannerScreenState extends State<AIScannerScreen> {
  bool _isAnalyzing = false;
  MealCategory _selectedCategory = MealCategory.lunch;
  final ImagePicker _picker = ImagePicker();

  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  bool _isCameraInitialized = false;
  FlashMode _flashMode = FlashMode.off;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    try {
      final nextMode = _flashMode == FlashMode.torch ? FlashMode.off : FlashMode.torch;
      await _cameraController!.setFlashMode(nextMode);
      if (mounted) {
        setState(() {
          _flashMode = nextMode;
        });
      }
    } catch (e) {
      debugPrint('Error toggling flash: $e');
    }
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        await _setupCameraController(_cameras[_selectedCameraIndex]);
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  Future<void> _setupCameraController(
      CameraDescription cameraDescription) async {
    if (_cameraController != null) {
      final oldController = _cameraController;
      _cameraController = null;
      if (mounted) {
        setState(() {
          _isCameraInitialized = false;
        });
      }
      try {
        await oldController?.dispose();
      } catch (_) {}
    }

    final newController = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
    );

    _cameraController = newController;

    try {
      await newController.initialize();
      if (mounted && _cameraController == newController) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing camera controller: $e');
      if (mounted && _cameraController == newController) {
        setState(() {
          _isCameraInitialized = false;
        });
      }
    }
  }

  void _flipCamera() async {
    if (_cameras.length < 2 || _isAnalyzing) return;
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _setupCameraController(_cameras[_selectedCameraIndex]);
  }

  /// Take photo from live camera preview or fallback to system camera
  Future<void> _captureFromCameraAndAnalyze() async {
    if (_isAnalyzing) return;

    try {
      Uint8List imageBytes;

      if (_cameraController != null &&
          _cameraController!.value.isInitialized) {
        final XFile file = await _cameraController!.takePicture();
        imageBytes = await file.readAsBytes();
      } else {
        final XFile? file = await _picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
        );
        if (file == null) return;
        imageBytes = await file.readAsBytes();
      }

      _analyzeImageBytes(imageBytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto: $e'),
          backgroundColor: AppTheme.alertDanger,
        ),
      );
    }
  }

  /// Select photo from phone gallery
  Future<void> _pickFromGalleryAndAnalyze() async {
    if (_isAnalyzing) return;

    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (file == null) return;
      final Uint8List imageBytes = await file.readAsBytes();
      _analyzeImageBytes(imageBytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar dari galeri: $e'),
          backgroundColor: AppTheme.alertDanger,
        ),
      );
    }
  }

  /// Send image bytes to GlukoLens AI for food analysis & verification
  Future<void> _analyzeImageBytes(Uint8List imageBytes) async {
    setState(() {
      _isAnalyzing = true;
    });

    try {
      final appState = context.read<AppState>();

      final result = await GeminiAIService.analyzeFoodImageResult(
        imageBytes: imageBytes,
        category: _selectedCategory,
        userProfile: appState.userProfile,
      );

      setState(() {
        _isAnalyzing = false;
      });

      if (!mounted) return;

      if (!result.isSuccess || result.mealEntry == null) {
        // NON-FOOD ERROR HANDLING: Do NOT add to dashboard, show warning dialog
        _showNonFoodErrorDialog(
          result.errorMessage ??
              'Objek dalam gambar tidak terdeteksi sebagai makanan atau minuman.',
        );
        return;
      }

      // Success: Navigate to detail result screen
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AnalysisResultScreen(mealEntry: result.mealEntry!),
        ),
      );
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
      });
      if (!mounted) return;
      _showNonFoodErrorDialog(
        'Gagal menganalisis gambar: Objek tidak dikenali sebagai makanan/minuman.',
      );
    }
  }

  /// Error Dialog for Non-Food Images with X close button & side-by-side Galeri / Foto Ulang buttons
  void _showNonFoodErrorDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: AppTheme.surfaceContainerLowest,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Row with Title and 'X' Close Symbol
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.no_meals_rounded,
                            color: AppTheme.alertDanger, size: 26),
                        const SizedBox(width: 10),
                        Expanded(
                          child: const Text(
                            'Objek Bukan Makanan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: AppTheme.alertDanger,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 'X' Symbol Button to Close Notification
                  Semantics(
                    button: true,
                    label: 'Tutup Notifikasi Error',
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: AppTheme.onSurfaceVariant, size: 22),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Message Body Text
              Text(
                message,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.onSurface,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 12),

              // Tips Box Container
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 18, color: AppTheme.primary),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tips: Arahkan kamera tepat ke piring atau gelas makanan/minuman yang akan dikonsumsi.',
                        style: TextStyle(
                            fontSize: 11, color: AppTheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Side-by-Side Action Buttons: [GALERI] & [FOTO ULANG]
              Row(
                children: [
                  // Left Button: Galeri
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        _pickFromGalleryAndAnalyze();
                      },
                      icon: const Icon(Icons.photo_library_rounded,
                          size: 18, color: AppTheme.primary),
                      label: const Text(
                        'Galeri',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppTheme.primary,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 46),
                        side: const BorderSide(color: AppTheme.primary, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(23),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Right Button: Foto Ulang (Acts like 'X' close button - simply closes drop notification to return to camera view)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop(); // Closes dialog, user is on live camera preview
                      },
                      icon: const Icon(Icons.camera_alt_rounded,
                          size: 18, color: Colors.white),
                      label: const Text(
                        'Foto Ulang',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 46),
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(23),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'GlukoLens AI Food Scanner',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _flashMode == FlashMode.torch ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _flashMode == FlashMode.torch ? Colors.amber : Colors.white,
            ),
            tooltip: _flashMode == FlashMode.torch ? 'Matikan Lampu Flash' : 'Nyalakan Lampu Flash',
            onPressed: _isAnalyzing ? null : _toggleFlash,
          ),
          IconButton(
            icon: const Icon(Icons.photo_library_rounded, color: Colors.white),
            tooltip: 'Pilih dari Galeri',
            onPressed: _isAnalyzing ? null : _pickFromGalleryAndAnalyze,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Clean Full View Camera Preview (No Middle Box Grid)
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Live Camera Feed
                  if (_isCameraInitialized && _cameraController != null)
                    SizedBox.expand(
                      child: FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width:
                              _cameraController!.value.previewSize?.height ?? 1,
                          height:
                              _cameraController!.value.previewSize?.width ?? 1,
                          child: CameraPreview(_cameraController!),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: const Color(0xFF1E293B),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.camera_alt_rounded,
                              size: 80,
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Menyiapkan kamera GlukoLens...',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Loading Overlay when Analyzing
                  if (_isAnalyzing)
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.black.withValues(alpha: 0.7),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: AppTheme.secondary),
                            SizedBox(height: 16),
                            Text(
                              'Menganalisis Makanan & Nutrisi via GlukoLens AI...',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Bottom Scan Controls Panel
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              color: Colors.black,
              child: Column(
                children: [
                  // Category Selection Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: MealCategory.values.map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCategory = cat;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.secondary
                                  : Colors.grey[850],
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              cat.displayName,
                              style: TextStyle(
                                color:
                                    isSelected ? Colors.white : Colors.grey[400],
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Shutter Controls Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        onPressed:
                            _isAnalyzing ? null : _pickFromGalleryAndAnalyze,
                        icon: const Icon(Icons.photo_library_rounded,
                            color: Colors.white, size: 32),
                        tooltip: 'Upload Gambar Galeri',
                      ),

                      // Main Circular Camera Shutter Button
                      GestureDetector(
                        onTap:
                            _isAnalyzing ? null : _captureFromCameraAndAnalyze,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_rounded,
                                color: Colors.white, size: 34),
                          ),
                        ),
                      ),

                      IconButton(
                        onPressed: (_isAnalyzing || _cameras.length < 2)
                            ? null
                            : _flipCamera,
                        icon: Icon(
                          Icons.flip_camera_ios_rounded,
                          color: _cameras.length >= 2
                              ? Colors.white
                              : Colors.grey[700],
                          size: 30,
                        ),
                        tooltip: 'Bolak-Balik Kamera',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pindai Makanan untuk Menghitung Gula & Kalori Otomatis',
                    style: TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
