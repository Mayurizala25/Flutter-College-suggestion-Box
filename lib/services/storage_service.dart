import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  static const int maxUploadBytes = 5 * 1024 * 1024;

  FirebaseStorage get _storage {
    // Use default FirebaseStorage instance which picks up app config.
    // Using instanceFor with an incorrect bucket string can cause
    // object-not-found errors when fetching download URLs.
    return FirebaseStorage.instance;
  }

  Future<String> uploadFile(File file, String folder) async {
    try {
      if (!await file.exists()) {
        throw Exception('File does not exist.');
      }

      final fileSize = await file.length();
      if (fileSize > maxUploadBytes) {
        throw Exception('File size must be 5MB or less.');
      }

      final fileName = file.path.split('/').last.split('\\').last;
      final timestamp = DateTime.now().microsecondsSinceEpoch;
      final uploadName = '${timestamp}_$fileName';
      final ref = _storage.ref().child('$folder/$uploadName');

      final snapshot = await ref.putFile(
        file,
        SettableMetadata(contentType: _contentTypeForPath(file.path)),
      );

      return snapshot.ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? 'Storage upload failed.');
    } catch (e) {
      throw Exception('Upload failed: $e');
    }
  }

  String _contentTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.mp4')) return 'video/mp4';
    if (lower.endsWith('.mov')) return 'video/quicktime';
    if (lower.endsWith('.webm')) return 'video/webm';
    return 'application/octet-stream';
  }
}
