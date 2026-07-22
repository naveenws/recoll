import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class ImageStorageService {
  static final ImageStorageService instance = ImageStorageService._internal();
  factory ImageStorageService() => instance;
  ImageStorageService._internal();

  Future<String?> saveImage(File imageFile) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(appDir.path, 'recall_space_images'));

      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final ext = p.extension(imageFile.path).isNotEmpty
          ? p.extension(imageFile.path)
          : '.jpg';
      final fileName = '${const Uuid().v4()}$ext';
      final savedPath = p.join(imagesDir.path, fileName);

      final savedFile = await imageFile.copy(savedPath);
      return savedFile.path;
    } catch (e) {
      debugPrint('Error saving image: $e');
      return null;
    }
  }

  Future<bool> deleteImage(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return false;
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
    } catch (e) {
      debugPrint('Error deleting image at $imagePath: $e');
    }
    return false;
  }
}
