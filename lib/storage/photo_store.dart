import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

const applicationPhotoMaxBytes = 900 * 1024;

class PhotoStore {
  Future<File> localFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/bellora-application-photo.jpg');
  }

  Future<String> saveCopy(String sourcePath) async {
    final dest = await localFile();
    await File(sourcePath).copy(dest.path);
    return dest.path;
  }

  Future<String> saveBytes(Uint8List bytes) async {
    final dest = await localFile();
    await dest.writeAsBytes(bytes, flush: true);
    return dest.path;
  }

  Future<Uint8List?> readBytes(String? path) async {
    if (path == null || path.isEmpty) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  Future<bool> exists(String? path) async {
    if (path == null || path.isEmpty) return false;
    return File(path).exists();
  }

  Future<void> deleteLocal() async {
    final file = await localFile();
    if (await file.exists()) {
      await file.delete();
    }
  }
}
