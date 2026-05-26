// ============================================================================
// services/storage_service.dart — Firebase Storage image uploads
// ============================================================================

import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads a local image file to Firebase Storage and returns the public download URL.
  Future<String> uploadDiagnosisImage(String uid, String imagePath) async {
    final file = File(imagePath);
    if (!file.existsSync()) throw Exception("Local image file not found");

    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('diagnosis_images').child(uid).child(fileName);

    // Upload file
    final uploadTask = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    // Get public URL
    final downloadUrl = await uploadTask.ref.getDownloadURL();
    return downloadUrl;
  }
}
