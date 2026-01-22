import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../utils/constants.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadServiceImage(File imageFile, String serviceId) async {
    try {
      final ref = _storage
          .ref()
          .child(AppConstants.serviceImagesPath)
          .child('$serviceId.jpg');

      await ref.putFile(imageFile);
      final url = await ref.getDownloadURL();
      return url;
    } catch (e) {
      throw Exception('Failed to upload service image: $e');
    }
  }

  Future<String> uploadStaffImage(File imageFile, String staffId) async {
    try {
      final ref = _storage
          .ref()
          .child(AppConstants.staffImagesPath)
          .child('$staffId.jpg');

      await ref.putFile(imageFile);
      final url = await ref.getDownloadURL();
      return url;
    } catch (e) {
      throw Exception('Failed to upload staff image: $e');
    }
  }

  Future<void> deleteImage(String imageUrl) async {
    try {
      await _storage.refFromURL(imageUrl).delete();
    } catch (e) {
      // Ignore if image doesn't exist
    }
  }
}
