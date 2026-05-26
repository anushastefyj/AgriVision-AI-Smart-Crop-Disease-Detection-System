// ============================================================================
// services/firestore_service.dart — Firestore CRUD operations
// ============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';
import '../models/diagnosis.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── User Profiles ────────────────────────────────────────────────────────

  Future<void> ensureUserProfile(User user) async {
    final docRef = _db.collection('users').doc(user.uid);
    final docSnap = await docRef.get();
    
    if (!docSnap.exists) {
      final newProfile = UserProfile(
        uid: user.uid,
        phoneNumber: user.phoneNumber ?? 'Unknown',
        createdAt: DateTime.now(),
      );
      await docRef.set(newProfile.toMap());
    }
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final docSnap = await _db.collection('users').doc(uid).get();
    if (docSnap.exists) return UserProfile.fromFirestore(docSnap);
    return null;
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    await _db.collection('users').doc(profile.uid).update(profile.toMap());
  }

  // ── Diagnoses ────────────────────────────────────────────────────────────

  Future<void> saveDiagnosis(String uid, Diagnosis diagnosis) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('diagnoses')
        .doc(diagnosis.id)
        .set(diagnosis.toJson());
  }

  Future<List<Diagnosis>> getDiagnoses(String uid) async {
    final querySnap = await _db
        .collection('users')
        .doc(uid)
        .collection('diagnoses')
        .orderBy('timestamp', descending: true)
        .get();
        
    return querySnap.docs.map((doc) {
      // Create a map that includes the ID
      final data = doc.data();
      data['id'] = doc.id;
      return Diagnosis.fromJson(data);
    }).toList();
  }

  Future<void> deleteDiagnosis(String uid, String diagnosisId) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('diagnoses')
        .doc(diagnosisId)
        .delete();
  }
}
