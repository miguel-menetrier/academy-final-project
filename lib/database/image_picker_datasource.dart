import 'dart:io';

import 'package:image_picker/image_picker.dart';

/// Contract for picking and deleting image files.
abstract class FileRepository {
  /// Captures a photo using the device camera and returns its file path.
  Future<String?> pickImageFromCamera();

  /// Selects an image from the device gallery and returns its file path.
  Future<String?> pickImageFromGallery();

  /// Deletes the image file located at [path] if it exists.
  Future<void> deleteImage(String path);
}

/// File repository implementation backed by [ImagePicker] and local storage.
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