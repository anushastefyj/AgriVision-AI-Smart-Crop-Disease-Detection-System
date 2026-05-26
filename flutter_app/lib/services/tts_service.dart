// ============================================================================
// services/tts_service.dart — Telugu Text-To-Speech Output
// ============================================================================

import 'package:flutter_tts/flutter_tts.dart';
import '../utils/constants.dart';

class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;

  late FlutterTts _flutterTts;
  bool _isInitialized = false;
  bool _isPlaying = false;

  TtsService._internal() {
    _initTts();
  }

  Future<void> _initTts() async {
    _flutterTts = FlutterTts();
    
    // Config for Android (iOS would need similar specific config if required)
    await _flutterTts.setLanguage(AppConstants.ttsLanguageTelugu);
    await _flutterTts.setSpeechRate(AppConstants.ttsSpeedDefault);
    await _flutterTts.setPitch(AppConstants.ttsPitchDefault);

    _flutterTts.setStartHandler(() {
      _isPlaying = true;
    });

    _flutterTts.setCompletionHandler(() {
      _isPlaying = false;
    });

    _flutterTts.setErrorHandler((msg) {
      _isPlaying = false;
    });

    _isInitialized = true;
  }

  bool get isPlaying => _isPlaying;

  /// Speak text in a specified language. Defaults to Telugu.
  Future<void> speak(String text, {bool inTelugu = true, double speed = AppConstants.ttsSpeedDefault}) async {
    if (!_isInitialized) await _initTts();
    
    await _flutterTts.setLanguage(
        inTelugu ? AppConstants.ttsLanguageTelugu : AppConstants.ttsLanguageEnglish);
    await _flutterTts.setSpeechRate(speed);
    
    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    if (_isPlaying) {
      await _flutterTts.stop();
      _isPlaying = false;
    }
  }

  /// Check if the device actually supports Telugu TTS
  Future<bool> isTeluguSupported() async {
    if (!_isInitialized) await _initTts();
    final languages = await _flutterTts.getLanguages;
    return languages.contains(AppConstants.ttsLanguageTelugu) || 
           languages.contains('te_IN') || 
           languages.contains('te');
  }
}
