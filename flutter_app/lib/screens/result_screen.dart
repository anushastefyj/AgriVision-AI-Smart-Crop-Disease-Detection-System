import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/diagnosis.dart';
import '../providers/language_provider.dart';
import '../services/tts_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class ResultScreen extends StatefulWidget {
  final Diagnosis diagnosis;

  const ResultScreen({super.key, required this.diagnosis});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final TtsService _tts = TtsService();

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  void _toggleTts(LanguageProvider lang) {
    if (_tts.isPlaying) {
      _tts.stop();
      setState(() {});
    } else {
      final isTelugu = lang.isTelugu;
      final crop = isTelugu ? widget.diagnosis.displayCropTelugu : widget.diagnosis.crop;
      final disease = isTelugu ? widget.diagnosis.displayDiseaseTelugu : widget.diagnosis.disease;
      final treatment = isTelugu ? widget.diagnosis.telugu.treatment : widget.diagnosis.treatment;
      
      String text = lang.str('tts_result')
          .replaceAll('{crop}', crop)
          .replaceAll('{disease}', disease)
          .replaceAll('{confidence}', (widget.diagnosis.confidence * 100).toInt().toString())
          .replaceAll('{treatment}', treatment);

      _tts.speak(text, inTelugu: isTelugu, speed: lang.ttsSpeed).then((_) {
        setState(() {}); // Update button state if needed
      });
      setState(() {});
    }
  }

  void _share(LanguageProvider lang) {
    final isTelugu = lang.isTelugu;
    final text = AppHelpers.buildShareText(
      crop: isTelugu ? widget.diagnosis.displayCropTelugu : widget.diagnosis.crop,
      disease: isTelugu ? widget.diagnosis.displayDiseaseTelugu : widget.diagnosis.disease,
      severity: isTelugu ? widget.diagnosis.displaySeverityTelugu : widget.diagnosis.severity,
      treatment: isTelugu ? widget.diagnosis.telugu.treatment : widget.diagnosis.treatment,
      inTelugu: isTelugu,
    );
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final diag = widget.diagnosis;
    final isTelugu = lang.isTelugu;

    return Scaffold(
      backgroundColor: AppConstants.backgroundLight,
      appBar: AppBar(
        title: Text(lang.str('result_title')),
        backgroundColor: Colors.white,
        foregroundColor: AppConstants.textDark,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _share(lang),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Image header
            if (diag.imagePath.startsWith('http'))
              Image.network(diag.imagePath, height: 250, width: double.infinity, fit: BoxFit.cover)
            else if (File(diag.imagePath).existsSync())
              Image.file(File(diag.imagePath), height: 250, width: double.infinity, fit: BoxFit.cover),
            
            // Result Card
            Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLG),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.paddingLG),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppConstants.primaryGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isTelugu ? diag.displayCropTelugu : diag.crop,
                              style: const TextStyle(color: AppConstants.primaryGreen, fontWeight: FontWeight.bold),
                            ),
                          ),
                          
                          // TTS Button
                          ElevatedButton.icon(
                            onPressed: () => _toggleTts(lang),
                            icon: Icon(_tts.isPlaying ? Icons.stop : Icons.volume_up, size: 20),
                            label: Text(lang.str(_tts.isPlaying ? 'stop_listening' : 'listen')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _tts.isPlaying ? AppConstants.severityHigh : AppConstants.accentOrange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                              minimumSize: const Size(0, 36),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Disease Name
                      Text(
                        isTelugu ? diag.displayDiseaseTelugu : diag.disease,
                        style: TextStyle(
                          fontSize: AppConstants.fontXL,
                          fontWeight: FontWeight.bold,
                          color: diag.isHealthy ? AppConstants.severityNone : AppConstants.severityHigh,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Stats Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              lang.str('confidence'),
                              AppHelpers.formatConfidence(diag.confidence),
                              AppHelpers.confidenceColor(diag.confidence),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              lang.str('severity'),
                              isTelugu ? diag.displaySeverityTelugu : diag.severity,
                              diag.severity.severityColor,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      if (diag.isHealthy)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              children: [
                                const Icon(Icons.check_circle, color: AppConstants.severityNone, size: 64),
                                const SizedBox(height: 16),
                                Text(
                                  lang.str('healthy_plant'),
                                  style: const TextStyle(fontSize: AppConstants.fontLG, fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      else ...[
                        // Treatment
                        _buildSectionInfo(lang.str('treatment'), isTelugu ? diag.telugu.treatment : diag.treatment, Icons.medical_services, Colors.blue),
                        const SizedBox(height: 16),
                        
                        // Prevention
                        _buildSectionInfo(lang.str('prevention'), isTelugu ? diag.telugu.prevention : diag.prevention, Icons.shield, AppConstants.primaryGreen),
                        const SizedBox(height: 16),
                        
                        // Organic
                        _buildSectionInfo(lang.str('organic_remedy'), isTelugu ? diag.telugu.organicRemedy : diag.organicRemedy, Icons.eco, AppConstants.accentOrange),
                      ]
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        border: Border.all(color: color.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppConstants.textGrey)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildSectionInfo(String title, String content, IconData icon, Color color) {
    if (content.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(fontSize: AppConstants.fontMD, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: const TextStyle(fontSize: 15, height: 1.5, color: AppConstants.textDark),
        ),
      ],
    );
  }
}
