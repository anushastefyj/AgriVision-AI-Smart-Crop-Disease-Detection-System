// ============================================================================
// utils/telugu_translations.dart — All UI strings in Telugu and English
// ============================================================================

import 'constants.dart';

class S {
  S._();

  // ── Core getter ────────────────────────────────────────────────────────────
  // Usage: S.of(language, 'app_name')   or   AppStrings.appName(language)
  static String of(AppLanguage lang, String key) {
    final entry = _strings[key];
    if (entry == null) return key;
    return lang == AppLanguage.telugu
        ? (entry['te'] ?? entry['en'] ?? key)
        : (entry['en'] ?? key);
  }

  // ── All UI strings ─────────────────────────────────────────────────────────
  static const Map<String, Map<String, String>> _strings = {
    // App identity
    'app_name': {
      'te': 'పంట వ్యాధి డాక్టర్',
      'en': 'Crop Disease Doctor',
    },
    'app_tagline': {
      'te': 'మీ పంటను ఆరోగ్యంగా ఉంచండి',
      'en': 'Keep your crops healthy',
    },

    // Home screen
    'select_crop': {
      'te': 'మీ పంటను ఎంచుకోండి',
      'en': 'Select Your Crop',
    },
    'take_photo': {
      'te': '📷 ఫోటో తీయండి',
      'en': '📷 Take Photo',
    },
    'upload_gallery': {
      'te': '🖼️ గ్యాలరీ నుండి ఎంచుకోండి',
      'en': '🖼️ Choose from Gallery',
    },
    'recent_diagnoses': {
      'te': 'తాజా వ్యాధి నిర్ధారణలు',
      'en': 'Recent Diagnoses',
    },
    'no_history': {
      'te': 'ఇంకా ఏ వ్యాధి నిర్ధారణ జరగలేదు.\nఒక ఆకు ఫోటో తీయడం ద్వారా మొదలుపెట్టండి!',
      'en': 'No diagnoses yet.\nStart by taking a leaf photo!',
    },

    // Crop names
    'cotton': {'te': 'పత్తి', 'en': 'Cotton'},
    'groundnut': {'te': 'వేరుశనగ', 'en': 'Groundnut'},
    'redgram': {'te': 'కందిపప్పు', 'en': 'Red Gram'},
    'chilli': {'te': 'మిరప', 'en': 'Chilli'},
    'maize': {'te': 'మొక్కజొన్న', 'en': 'Maize'},
    'all_crops': {'te': 'అన్ని పంటలు', 'en': 'All Crops'},

    // Camera screen
    'camera_title': {
      'te': 'ఆకు ఫోటో తీయండి',
      'en': 'Capture Leaf Photo',
    },
    'camera_hint': {
      'te': 'ఆకును ఫ్రేమ్‌లో మధ్యలో పెట్టండి. మంచి వెలుతురులో ఫోటో తీయండి.',
      'en': 'Center the leaf in the frame. Take photo in good lighting.',
    },
    'analyze_image': {
      'te': '🔍 వ్యాధి నిర్ధారణ చేయండి',
      'en': '🔍 Analyze Image',
    },
    'retake_photo': {
      'te': '🔄 మళ్ళీ తీయండి',
      'en': '🔄 Retake',
    },
    'analyzing': {
      'te': 'విశ్లేషిస్తున్నాం...',
      'en': 'Analyzing...',
    },
    'please_wait': {
      'te': 'దయచేసి వేచి ఉండండి',
      'en': 'Please wait',
    },

    // Result screen
    'result_title': {
      'te': 'వ్యాధి నిర్ధారణ ఫలితం',
      'en': 'Diagnosis Result',
    },
    'confidence': {
      'te': 'నిర్ధారణ ఖచ్చితత్వం',
      'en': 'Confidence',
    },
    'severity': {
      'te': 'తీవ్రత',
      'en': 'Severity',
    },
    'symptoms': {
      'te': 'లక్షణాలు',
      'en': 'Symptoms',
    },
    'treatment': {
      'te': '💊 చికిత్స',
      'en': '💊 Treatment',
    },
    'prevention': {
      'te': '🛡️ నివారణ',
      'en': '🛡️ Prevention',
    },
    'organic_remedy': {
      'te': '🌿 సేంద్రీయ పరిష్కారం',
      'en': '🌿 Organic Remedy',
    },
    'healthy_plant': {
      'te': 'మొక్క ఆరోగ్యంగా ఉంది! 🎉',
      'en': 'Plant is Healthy! 🎉',
    },
    'listen': {
      'te': '🔊 వినండి',
      'en': '🔊 Listen',
    },
    'stop_listening': {
      'te': '⏹️ ఆపండి',
      'en': '⏹️ Stop',
    },
    'share': {
      'te': '📤 షేర్ చేయండి',
      'en': '📤 Share',
    },
    'save': {
      'te': '💾 సేవ్ చేయండి',
      'en': '💾 Save',
    },
    'saved': {
      'te': '✅ సేవ్ అయింది!',
      'en': '✅ Saved!',
    },
    'new_diagnosis': {
      'te': '🔁 మళ్ళీ చేయండి',
      'en': '🔁 New Diagnosis',
    },

    // Severity levels
    'severity_high': {'te': 'అధిక తీవ్రత', 'en': 'High Severity'},
    'severity_medium': {'te': 'మధ్యస్థ తీవ్రత', 'en': 'Medium Severity'},
    'severity_low': {'te': 'తక్కువ తీవ్రత', 'en': 'Low Severity'},
    'severity_none': {'te': 'ఆరోగ్యకరం', 'en': 'Healthy'},

    // History screen
    'history_title': {
      'te': 'చరిత్ర',
      'en': 'History',
    },
    'filter_by_crop': {
      'te': 'పంట ద్వారా వడపోత',
      'en': 'Filter by Crop',
    },
    'delete_confirm': {
      'te': 'ఈ నిర్ధారణను తొలగించాలా?',
      'en': 'Delete this diagnosis?',
    },
    'delete': {'te': 'తొలగించు', 'en': 'Delete'},
    'cancel': {'te': 'రద్దు', 'en': 'Cancel'},
    'clear_all': {'te': 'అన్నీ తొలగించు', 'en': 'Clear All'},
    'clear_all_confirm': {
      'te': 'అన్ని చరిత్రను తొలగించాలా?',
      'en': 'Delete all history?',
    },

    // Settings screen
    'settings_title': {
      'te': 'సెట్టింగులు',
      'en': 'Settings',
    },
    'language_setting': {
      'te': 'భాష',
      'en': 'Language',
    },
    'language_telugu': {'te': 'తెలుగు', 'en': 'Telugu'},
    'language_english': {'te': 'ఇంగ్లీష్', 'en': 'English'},
    'voice_speed': {
      'te': 'వాయిస్ వేగం',
      'en': 'Voice Speed',
    },
    'voice_speed_slow': {'te': 'నెమ్మది', 'en': 'Slow'},
    'voice_speed_normal': {'te': 'సాధారణ', 'en': 'Normal'},
    'voice_speed_fast': {'te': 'వేగంగా', 'en': 'Fast'},
    'about_app': {
      'te': 'యాప్ గురించి',
      'en': 'About App',
    },
    'about_desc': {
      'te': 'ఈ యాప్ AI సాంకేతికత వాడి రైతులకు పంట వ్యాధులను గుర్తించడానికి సహాయపడుతుంది.',
      'en': 'This app uses AI technology to help farmers identify crop diseases.',
    },
    'version': {'te': 'వెర్షన్', 'en': 'Version'},
    'contact_support': {
      'te': 'సహాయానికి సంప్రదించండి',
      'en': 'Contact Support',
    },
    'clear_history': {
      'te': 'చరిత్ర తొలగించు',
      'en': 'Clear History',
    },
    'api_url_setting': {
      'te': 'API చిరునామా',
      'en': 'API URL',
    },

    // Error messages
    'error_no_image': {
      'te': 'దయచేసి ముందు ఒక ఫోటో ఎంచుకోండి',
      'en': 'Please select an image first',
    },
    'error_image_too_large': {
      'te': 'ఫోటో సైజు చాలా పెద్దది. 5MB కంటే తక్కువ ఉండాలి.',
      'en': 'Image too large. Must be under 5MB.',
    },
    'error_api': {
      'te': 'నెట్‌వర్క్ లోపం. మళ్ళీ ప్రయత్నించండి.',
      'en': 'Network error. Please try again.',
    },
    'error_server': {
      'te': 'సర్వర్ లోపం. కొంత సేపు తర్వాత మళ్ళీ ప్రయత్నించండి.',
      'en': 'Server error. Please try again later.',
    },
    'error_generic': {
      'te': 'ఏదో తప్పు జరిగింది. మళ్ళీ ప్రయత్నించండి.',
      'en': 'Something went wrong. Please try again.',
    },
    'retry': {'te': 'మళ్ళీ ప్రయత్నించు', 'en': 'Retry'},

    // Navigation
    'nav_home': {'te': 'హోమ్', 'en': 'Home'},
    'nav_history': {'te': 'చరిత్ర', 'en': 'History'},
    'nav_settings': {'te': 'సెట్టింగులు', 'en': 'Settings'},

    // Share text template
    'share_template': {
      'te': '🌿 పంట వ్యాధి నిర్ధారణ\n\nపంట: {crop}\nవ్యాధి: {disease}\nతీవ్రత: {severity}\n\nచికిత్స: {treatment}\n\n📱 పంట వ్యాధి డాక్టర్ యాప్ ద్వారా',
      'en': '🌿 Crop Disease Diagnosis\n\nCrop: {crop}\nDisease: {disease}\nSeverity: {severity}\n\nTreatment: {treatment}\n\n📱 via Crop Disease Doctor App',
    },

    // TTS read-out text
    'tts_result': {
      'te': 'మీ {crop} లో {disease} వ్యాధి గుర్తించబడింది. నిర్ధారణ ఖచ్చితత్వం {confidence} శాతం. {treatment}',
      'en': '{disease} detected in your {crop}. Confidence: {confidence} percent. {treatment}',
    },
  };
}
