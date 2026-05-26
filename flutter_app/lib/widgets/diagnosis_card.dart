import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/diagnosis.dart';
import '../providers/language_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class DiagnosisCard extends StatelessWidget {
  final Diagnosis diagnosis;
  final VoidCallback onTap;

  const DiagnosisCard({
    super.key,
    required this.diagnosis,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isTelugu = lang.isTelugu;

    final cropName = isTelugu ? diagnosis.displayCropTelugu : diagnosis.crop;
    final diseaseName = isTelugu ? diagnosis.displayDiseaseTelugu : diagnosis.disease;
    final severityText = isTelugu ? diagnosis.displaySeverityTelugu : diagnosis.severity;
    
    final color = AppHelpers.confidenceColor(diagnosis.confidence);
    final emoji = diagnosis.cropModel?.emoji ?? '🌱';

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingMD),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMD),
          child: Row(
            children: [
              // Image Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(AppConstants.radiusSM),
                child: SizedBox(
                  width: 70,
                  height: 70,
                  child: _buildThumbnail(),
                ),
              ),
              const SizedBox(width: 16),
              
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$emoji $cropName',
                          style: const TextStyle(
                            fontSize: AppConstants.fontSM,
                            color: AppConstants.textGrey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          AppHelpers.formatDate(diagnosis.timestamp),
                          style: const TextStyle(
                            fontSize: AppConstants.fontXS,
                            color: AppConstants.textGrey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      diseaseName,
                      style: const TextStyle(
                        fontSize: AppConstants.fontMD,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildBadge(
                          severityText,
                          diagnosis.severity.severityColor,
                        ),
                        const SizedBox(width: 8),
                        _buildBadge(
                          '${(diagnosis.confidence * 100).toInt()}%',
                          color,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    if (diagnosis.imagePath.startsWith('http')) {
      return Image.network(
        diagnosis.imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    } else {
      final file = File(diagnosis.imagePath);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover);
      }
      return _buildPlaceholder();
    }
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey[200],
      child: const Icon(Icons.image_not_supported, color: Colors.grey),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: AppConstants.fontXS,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
