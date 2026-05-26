import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/language_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../providers/auth_provider.dart';
import '../services/camera_service.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/loading_overlay.dart';
import 'result_screen.dart';

class CameraScreen extends StatefulWidget {
  final String source; // 'camera' or 'gallery'

  const CameraScreen({super.key, required this.source});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  String? _imagePath;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    // Launch picker automatically when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pickImage();
    });
  }

  Future<void> _pickImage() async {
    final path = widget.source == 'camera'
        ? await CameraService().takePicture()
        : await CameraService().pickFromGallery();

    if (path != null) {
      setState(() => _imagePath = path);
    } else {
      // User cancelled
      if (mounted && _imagePath == null) Navigator.pop(context);
    }
  }

  Future<void> _analyzeImage() async {
    if (_imagePath == null) return;

    setState(() => _isProcessing = true);
    final lang = context.read<LanguageProvider>();

    try {
      final diagnosisId = const Uuid().v4();
      final diagnosis = await ApiService().predict(_imagePath!, diagnosisId);

      if (mounted) {
        // Save to history
        final auth = context.read<AuthProvider>();
        context.read<DiagnosisProvider>().addDiagnosis(diagnosis, auth.user?.uid);

        // Navigate to result
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(diagnosis: diagnosis),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        AppHelpers.showSnack(
          context,
          '${lang.str('error_generic')}\n$e',
          isError: true,
          duration: const Duration(seconds: 5),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(lang.str('camera_title')),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: LoadingOverlay(
        isLoading: _isProcessing,
        message: lang.str('analyzing'),
        child: Column(
          children: [
            Expanded(
              child: _imagePath == null
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppConstants.paddingMD),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                        child: Image.file(
                          File(_imagePath!),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
            ),
            
            // Bottom controls
            Container(
              color: Colors.black87,
              padding: const EdgeInsets.all(AppConstants.paddingLG),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.refresh, color: Colors.white),
                        label: Text(
                          lang.str('retake_photo'),
                          style: const TextStyle(color: Colors.white),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Colors.white54),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: _imagePath != null && !_isProcessing ? _analyzeImage : null,
                        icon: const Icon(Icons.analytics, color: Colors.white),
                        label: Text(
                          lang.str('analyze_image'),
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.primaryGreen,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
