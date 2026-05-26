// ============================================================================
// services/sync_service.dart — Offline caching and Firebase sync
// ============================================================================

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/diagnosis.dart';
import 'firestore_service.dart';
import 'storage_service.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final Connectivity _connectivity = Connectivity();
  
  /// Check if the device currently has internet access
  Future<bool> hasInternet() async {
    final result = await _connectivity.checkConnectivity();
    // Using contains since connectivity_plus 5.0+ returns List<ConnectivityResult>
    return !result.contains(ConnectivityResult.none);
  }

  /// Synchronize local unsynced diagnoses to Firestore if online
  Future<void> syncOfflineData(String uid) async {
    if (!await hasInternet()) return;

    final prefs = await SharedPreferences.getInstance();
    final unsyncedKeys = prefs.getStringList('unsynced_diagnoses') ?? [];
    
    if (unsyncedKeys.isEmpty) return;

    final successfullySynced = <String>[];

    for (final key in unsyncedKeys) {
      final dataStr = prefs.getString('diagnosis_$key');
      if (dataStr != null) {
        try {
          final diag = Diagnosis.fromJson(
            // We need to parse json string back to map to feed into fromJson
            // Wait, our fromJson expects Map<String, dynamic>. 
            // So we need to use jsonDecode.
            _safeDecode(dataStr)
          );

          // 1. Upload image to storage
          final imageUrl = await StorageService().uploadDiagnosisImage(uid, diag.imagePath);
          
          // 2. Update diagnosis with remote image URL
          final updatedDiag = diag.copyWith(imagePath: imageUrl);

          // 3. Save to Firestore
          await FirestoreService().saveDiagnosis(uid, updatedDiag);
          
          successfullySynced.add(key);
        } catch (e) {
          // Keep it in unsynced list to try again later
          print('Failed to sync $key: $e');
        }
      } else {
        // Data missing, remove from sync list
        successfullySynced.add(key);
      }
    }

    // Clean up synced items
    if (successfullySynced.isNotEmpty) {
      final remaining = unsyncedKeys.where((k) => !successfullySynced.contains(k)).toList();
      await prefs.setStringList('unsynced_diagnoses', remaining);
      
      for (final key in successfullySynced) {
        await prefs.remove('diagnosis_$key');
      }
    }
  }

  /// Mark a diagnosis for background syncing
  Future<void> queueForSync(Diagnosis diagnosis) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Save the actual diagnosis data
    import 'dart:convert';
    await prefs.setString('diagnosis_${diagnosis.id}', jsonEncode(diagnosis.toJson()));
    
    // Add to queue
    final queue = prefs.getStringList('unsynced_diagnoses') ?? [];
    if (!queue.contains(diagnosis.id)) {
      queue.add(diagnosis.id);
      await prefs.setStringList('unsynced_diagnoses', queue);
    }
  }

  Map<String, dynamic> _safeDecode(String source) {
    import 'dart:convert';
    return jsonDecode(source) as Map<String, dynamic>;
  }
}
