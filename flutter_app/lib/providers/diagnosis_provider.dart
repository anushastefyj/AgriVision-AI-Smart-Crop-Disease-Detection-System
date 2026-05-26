// ============================================================================
// providers/diagnosis_provider.dart — Manages diagnosis history & offline caching
// ============================================================================

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/diagnosis.dart';
import '../services/firestore_service.dart';
import '../services/sync_service.dart';
import '../utils/constants.dart';

class DiagnosisProvider extends ChangeNotifier {
  List<Diagnosis> _history = [];
  bool _isLoading = false;

  List<Diagnosis> get history => _history;
  bool get isLoading => _isLoading;

  final FirestoreService _firestore = FirestoreService();
  final SyncService _sync = SyncService();

  // ── Load History ─────────────────────────────────────────────────────────

  Future<void> loadHistory(String? uid) async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Try to load from Firestore if authenticated
      if (uid != null && await _sync.hasInternet()) {
        _history = await _firestore.getDiagnoses(uid);
        await _cacheLocal(_history);
      } else {
        // 2. Load from local cache
        _history = await _loadLocal();
      }
    } catch (e) {
      print('Error loading history: $e');
      _history = await _loadLocal(); // Fallback to local
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Save Diagnosis ───────────────────────────────────────────────────────

  Future<void> addDiagnosis(Diagnosis diagnosis, String? uid) async {
    // Add to local state
    _history.insert(0, diagnosis);
    
    // Ensure we don't exceed max history locally
    if (_history.length > AppConstants.maxHistoryCount) {
      _history = _history.sublist(0, AppConstants.maxHistoryCount);
    }
    
    notifyListeners();
    await _cacheLocal(_history);

    // Save to Firestore (or queue for sync)
    if (uid != null) {
      if (await _sync.hasInternet()) {
        try {
          await _firestore.saveDiagnosis(uid, diagnosis);
        } catch (e) {
          // If direct save fails, queue it
          await _sync.queueForSync(diagnosis);
        }
      } else {
        await _sync.queueForSync(diagnosis);
      }
    }
  }

  // ── Delete Diagnosis ─────────────────────────────────────────────────────

  Future<void> deleteDiagnosis(String id, String? uid) async {
    _history.removeWhere((d) => d.id == id);
    notifyListeners();
    await _cacheLocal(_history);

    if (uid != null && await _sync.hasInternet()) {
      try {
        await _firestore.deleteDiagnosis(uid, id);
      } catch (e) {
        print('Error deleting remote diagnosis: $e');
      }
    }
  }

  Future<void> clearHistory(String? uid) async {
    final toDelete = List<Diagnosis>.from(_history);
    _history.clear();
    notifyListeners();
    await _cacheLocal(_history);

    if (uid != null && await _sync.hasInternet()) {
      for (final d in toDelete) {
        try {
          await _firestore.deleteDiagnosis(uid, d.id);
        } catch (_) {}
      }
    }
  }

  // ── Local Caching Helpers ────────────────────────────────────────────────

  Future<void> _cacheLocal(List<Diagnosis> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyDiagnoses, Diagnosis.encodeList(list));
  }

  Future<List<Diagnosis>> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(AppConstants.keyDiagnoses);
    if (data == null) return [];
    return Diagnosis.decodeList(data);
  }
}
