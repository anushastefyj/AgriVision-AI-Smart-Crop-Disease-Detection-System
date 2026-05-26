// ============================================================================
// models/diagnosis.dart — Diagnosis result data model
// ============================================================================

import 'dart:convert';
import 'crop.dart';

class TopPrediction {
  final int rank;
  final String classKey;
  final String disease;
  final double confidence;

  const TopPrediction({
    required this.rank,
    required this.classKey,
    required this.disease,
    required this.confidence,
  });

  factory TopPrediction.fromJson(Map<String, dynamic> j) => TopPrediction(
        rank: j['rank'] ?? 0,
        classKey: j['class_key'] ?? '',
        disease: j['disease'] ?? '',
        confidence: (j['confidence'] ?? 0.0).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'rank': rank,
        'class_key': classKey,
        'disease': disease,
        'confidence': confidence,
      };
}

class TeluguInfo {
  final String diseaseName;
  final String cropName;
  final String severity;
  final String treatment;
  final String prevention;
  final String organicRemedy;

  const TeluguInfo({
    required this.diseaseName,
    required this.cropName,
    required this.severity,
    required this.treatment,
    required this.prevention,
    required this.organicRemedy,
  });

  factory TeluguInfo.fromJson(Map<String, dynamic> j) => TeluguInfo(
        diseaseName:   j['disease_name'] ?? '',
        cropName:      j['crop_name'] ?? '',
        severity:      j['severity'] ?? '',
        treatment:     j['treatment'] ?? '',
        prevention:    j['prevention'] ?? '',
        organicRemedy: j['organic_remedy'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'disease_name':  diseaseName,
        'crop_name':     cropName,
        'severity':      severity,
        'treatment':     treatment,
        'prevention':    prevention,
        'organic_remedy': organicRemedy,
      };
}

class Diagnosis {
  final String id;
  final String imagePath;           // local file path
  final DateTime timestamp;

  // English fields (from API)
  final String disease;
  final String crop;
  final double confidence;
  final String severity;
  final bool isHealthy;
  final String symptoms;
  final String treatment;
  final String prevention;
  final String organicRemedy;

  // Telugu fields
  final TeluguInfo telugu;

  // Top predictions
  final List<TopPrediction> topPredictions;

  // Meta
  final double inferenceTimeMs;
  final String modelVersion;
  final bool demoMode;

  const Diagnosis({
    required this.id,
    required this.imagePath,
    required this.timestamp,
    required this.disease,
    required this.crop,
    required this.confidence,
    required this.severity,
    required this.isHealthy,
    required this.symptoms,
    required this.treatment,
    required this.prevention,
    required this.organicRemedy,
    required this.telugu,
    required this.topPredictions,
    required this.inferenceTimeMs,
    required this.modelVersion,
    required this.demoMode,
  });

  // ── Derived properties ────────────────────────────────────────────────────
  String get cropId => Crop.idFromClassKey('${crop}__x');

  Crop? get cropModel => Crop.fromId(
      crop.toLowerCase().replaceAll(' ', '').replaceAll('gram', 'gram'));

  String get displayDiseaseTelugu =>
      telugu.diseaseName.isNotEmpty ? telugu.diseaseName : disease;

  String get displayCropTelugu =>
      telugu.cropName.isNotEmpty ? telugu.cropName : crop;

  String get displaySeverityTelugu =>
      telugu.severity.isNotEmpty ? telugu.severity : severity;

  // ── Factory: parse API JSON response ──────────────────────────────────────
  factory Diagnosis.fromApiJson(
    Map<String, dynamic> j, {
    required String id,
    required String imagePath,
  }) {
    final teluguJson = j['telugu'] as Map<String, dynamic>? ?? {};
    final topPreds = (j['top_predictions'] as List<dynamic>? ?? [])
        .map((e) => TopPrediction.fromJson(e as Map<String, dynamic>))
        .toList();

    return Diagnosis(
      id:              id,
      imagePath:       imagePath,
      timestamp:       DateTime.now(),
      disease:         j['disease'] ?? 'Unknown',
      crop:            j['crop'] ?? 'Unknown',
      confidence:      (j['confidence'] ?? 0.0).toDouble(),
      severity:        j['severity'] ?? 'Unknown',
      isHealthy:       j['is_healthy'] ?? false,
      symptoms:        j['symptoms'] ?? '',
      treatment:       j['treatment'] ?? '',
      prevention:      j['prevention'] ?? '',
      organicRemedy:   j['organic_remedy'] ?? '',
      telugu:          TeluguInfo.fromJson(teluguJson),
      topPredictions:  topPreds,
      inferenceTimeMs: (j['inference_time_ms'] ?? 0.0).toDouble(),
      modelVersion:    j['model_version'] ?? '1.0',
      demoMode:        j['demo_mode'] ?? false,
    );
  }

  // ── Serialization (for SharedPreferences) ─────────────────────────────────
  Map<String, dynamic> toJson() => {
        'id':               id,
        'imagePath':        imagePath,
        'timestamp':        timestamp.toIso8601String(),
        'disease':          disease,
        'crop':             crop,
        'confidence':       confidence,
        'severity':         severity,
        'isHealthy':        isHealthy,
        'symptoms':         symptoms,
        'treatment':        treatment,
        'prevention':       prevention,
        'organicRemedy':    organicRemedy,
        'telugu':           telugu.toJson(),
        'topPredictions':   topPredictions.map((p) => p.toJson()).toList(),
        'inferenceTimeMs':  inferenceTimeMs,
        'modelVersion':     modelVersion,
        'demoMode':         demoMode,
      };

  factory Diagnosis.fromJson(Map<String, dynamic> j) {
    final teluguJson = j['telugu'] as Map<String, dynamic>? ?? {};
    final topPreds = (j['topPredictions'] as List<dynamic>? ?? [])
        .map((e) => TopPrediction.fromJson(e as Map<String, dynamic>))
        .toList();

    return Diagnosis(
      id:              j['id'] ?? '',
      imagePath:       j['imagePath'] ?? '',
      timestamp:       DateTime.tryParse(j['timestamp'] ?? '') ?? DateTime.now(),
      disease:         j['disease'] ?? '',
      crop:            j['crop'] ?? '',
      confidence:      (j['confidence'] ?? 0.0).toDouble(),
      severity:        j['severity'] ?? '',
      isHealthy:       j['isHealthy'] ?? false,
      symptoms:        j['symptoms'] ?? '',
      treatment:       j['treatment'] ?? '',
      prevention:      j['prevention'] ?? '',
      organicRemedy:   j['organicRemedy'] ?? '',
      telugu:          TeluguInfo.fromJson(teluguJson),
      topPredictions:  topPreds,
      inferenceTimeMs: (j['inferenceTimeMs'] ?? 0.0).toDouble(),
      modelVersion:    j['modelVersion'] ?? '1.0',
      demoMode:        j['demoMode'] ?? false,
    );
  }

  // ── Encode / decode list for SharedPreferences ────────────────────────────
  static String encodeList(List<Diagnosis> list) =>
      jsonEncode(list.map((d) => d.toJson()).toList());

  static List<Diagnosis> decodeList(String encoded) {
    try {
      final list = jsonDecode(encoded) as List<dynamic>;
      return list
          .map((e) => Diagnosis.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Diagnosis copyWith({String? imagePath}) => Diagnosis(
        id: id, imagePath: imagePath ?? this.imagePath,
        timestamp: timestamp, disease: disease, crop: crop,
        confidence: confidence, severity: severity, isHealthy: isHealthy,
        symptoms: symptoms, treatment: treatment, prevention: prevention,
        organicRemedy: organicRemedy, telugu: telugu,
        topPredictions: topPredictions, inferenceTimeMs: inferenceTimeMs,
        modelVersion: modelVersion, demoMode: demoMode,
      );
}
