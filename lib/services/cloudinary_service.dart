import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';

class CloudinaryService {
  final cloudinary = CloudinaryPublic(
    'YOUR_CLOUD_NAME',      // حطي هنا cloud name من Cloudinary
    'YOUR_UPLOAD_PRESET',   // حطي هنا upload preset unsigned
  );

  Future<String> uploadImage(File imageFile, String folderName) async {
    try {
      final response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: folderName,
        ),
      );
      return response.secureUrl; // ده رابط الصورة النهائي
    } on CloudinaryException catch (e) {
      print(e.message);
      rethrow;
    }
  }
}
