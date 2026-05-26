import 'package:flutter/material.dart';
import '../models/crop.dart';
import '../providers/language_provider.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';

class CropCard extends StatelessWidget {
  final Crop crop;
  final VoidCallback onTap;
  final bool isSelected;

  const CropCard({
    super.key,
    required this.crop,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? crop.color.withOpacity(0.15) : AppConstants.surfaceWhite,
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
          border: Border.all(
            color: isSelected ? crop.color : AppConstants.dividerColor,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            if (!isSelected)
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Emoji icon
            Container(
              padding: const EdgeInsets.all(AppConstants.paddingSM),
              decoration: BoxDecoration(
                color: crop.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Text(
                crop.emoji,
                style: const TextStyle(fontSize: 32),
              ),
            ),
            const SizedBox(height: 8),
            
            // Name
            Text(
              crop.name(lang.currentLanguage),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppConstants.fontMD,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? crop.color : AppConstants.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
