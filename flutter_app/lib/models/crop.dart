// ============================================================================
// models/crop.dart — Crop data model
// ============================================================================

import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class Crop {
  final String id;
  final String nameEnglish;
  final String nameTelugu;

  const Crop({
    required this.id,
    required this.nameEnglish,
    required this.nameTelugu,
  });

  String get emoji => AppHelpers.cropEmoji(id);
  Color get color => AppHelpers.cropColor(id);

  String name(AppLanguage lang) =>
      lang == AppLanguage.telugu ? nameTelugu : nameEnglish;

  // ── All supported crops ───────────────────────────────────────────────────
  static const List<Crop> all = [
    Crop(id: 'cotton',    nameEnglish: 'Cotton',    nameTelugu: 'పత్తి'),
    Crop(id: 'groundnut', nameEnglish: 'Groundnut', nameTelugu: 'వేరుశనగ'),
    Crop(id: 'redgram',   nameEnglish: 'Red Gram',  nameTelugu: 'కందిపప్పు'),
    Crop(id: 'chilli',    nameEnglish: 'Chilli',    nameTelugu: 'మిరప'),
    Crop(id: 'maize',     nameEnglish: 'Maize',     nameTelugu: 'మొక్కజొన్న'),
  ];

  static Crop? fromId(String id) {
    try {
      return all.firstWhere((c) => c.id == id.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  // Derive crop ID from the API's class key (e.g. "Cotton__Bollworm" → "cotton")
  static String idFromClassKey(String classKey) {
    final crop = classKey.split('__').first.toLowerCase();
    switch (crop) {
      case 'redgram':   return 'redgram';
      case 'cotton':    return 'cotton';
      case 'groundnut': return 'groundnut';
      case 'chilli':    return 'chilli';
      case 'maize':     return 'maize';
      default:          return crop;
    }
  }
}
