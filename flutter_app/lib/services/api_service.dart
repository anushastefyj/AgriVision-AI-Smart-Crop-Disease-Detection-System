// ============================================================================
// services/api_service.dart — Connects to Phase 2 FastAPI Backend
// ============================================================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/diagnosis.dart';
import '../utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  /// Check if the backend is reachable
  Future<bool> checkHealth() async {
    try {
      final res = await http
          .get(Uri.parse('${AppConstants.apiBaseUrl}/health'))
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Upload an image to the API and get the diagnosis (with retry logic)
  Future<Diagnosis> predict(String imagePath, String diagnosisId) async {
    int maxRetries = 3;
    int currentTry = 0;
    
    while (currentTry < maxRetries) {
      try {
        return await _attemptPredict(imagePath, diagnosisId);
      } catch (e) {
        currentTry++;
        if (currentTry >= maxRetries) {
          rethrow;
        }
        // Exponential backoff: 2s, 4s...
        await Future.delayed(Duration(seconds: 2 * currentTry));
      }
    }
    throw Exception('Failed after multiple retries');
  }

  Future<Diagnosis> _attemptPredict(String imagePath, String diagnosisId) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/predict');
    
    final request = http.MultipartRequest('POST', uri)
      ..headers['X-API-Key'] = AppConstants.apiKey
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          imagePath,
          contentType: MediaType('image', 'jpeg'), // Backend accepts jpg/png/etc
        ),
      );

    final streamedResponse = await request.send().timeout(AppConstants.apiTimeout);
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final jsonMap = jsonDecode(response.body) as Map<String, dynamic>;
      return Diagnosis.fromApiJson(jsonMap, id: diagnosisId, imagePath: imagePath);
    } else {
      String errorMessage = 'Server error (${response.statusCode})';
      try {
        final errorJson = jsonDecode(response.body);
        errorMessage = errorJson['detail'] ?? errorJson['error'] ?? errorMessage;
      } catch (_) {}
      throw Exception(errorMessage);
    }
  }
}
