// ============================================================================
// services/camera_service.dart — Device camera and gallery integration
// ============================================================================

import 'package:image_picker/image_picker.dart';

class CameraService {
  static final CameraService _instance = CameraService._internal();
  factory CameraService() => _instance;
  CameraService._internal();

  final ImagePicker _picker = ImagePicker();

  /// Take a picture using the device camera
  Future<String?> takePicture() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70, // Compressed for 3G networks
    );
    return image?.path;
  }

  /// Pick an image from the gallery
  Future<String?> pickFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70, // Compressed for 3G networks
    );
    return image?.path;
  }
}
