import 'dart:io';

import 'package:image_picker/image_picker.dart';

abstract class FileRepository {
  Future<String?> pickImageFromCamera();

  Future<String?> pickImageFromGallery();

  Future<void> deleteImage(String path);
}

class ImageFileRepository implements FileRepository {
  final ImagePicker _picker = ImagePicker();

  @override
  Future<String?> pickImageFromCamera() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      return image?.path;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<String?> pickImageFromGallery() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      return image?.path;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> deleteImage(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete image at path: $path');
    }
  }
}
