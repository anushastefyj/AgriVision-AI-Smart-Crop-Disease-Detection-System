// ============================================================================
// providers/language_provider.dart — State management for Language & TTS
// ============================================================================

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import '../utils/telugu_translations.dart';

class LanguageProvider extends ChangeNotifier {
  AppLanguage _currentLanguage = AppLanguage.telugu;
  double _ttsSpeed = AppConstants.ttsSpeedDefault;

  LanguageProvider() {
    _loadSettings();
  }

  AppLanguage get currentLanguage => _currentLanguage;
  double get ttsSpeed => _ttsSpeed;
  bool get isTelugu => _currentLanguage == AppLanguage.telugu;

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    final savedLang = prefs.getString(AppConstants.keyLanguage);
    if (savedLang == 'english') {
      _currentLanguage = AppLanguage.english;
    } else {
      _currentLanguage = AppLanguage.telugu;
    }

    _ttsSpeed = prefs.getDouble(AppConstants.keyTtsSpeed) ?? AppConstants.ttsSpeedDefault;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_currentLanguage == language) return;
    
    _currentLanguage = language;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.keyLanguage,
      language == AppLanguage.telugu ? 'telugu' : 'english',
    );
  }

  Future<void> toggleLanguage() async {
    final newLang = isTelugu ? AppLanguage.english : AppLanguage.telugu;
    await setLanguage(newLang);
  }

  Future<void> setTtsSpeed(double speed) async {
    _ttsSpeed = speed;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(AppConstants.keyTtsSpeed, speed);
  }

  // Easy string access helper
  String str(String key) => S.of(_currentLanguage, key);
}
