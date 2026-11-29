import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/utils/id_generator.dart';

/// Keeps photo files in a folder the system does not clear. The picker
/// returns files in a cache folder, so they are copied here.
abstract interface class PhotoStorage {
  /// Copies the file at [sourcePath] into the photo folder and returns the
  /// path of the copy.
  Future<String> save(String sourcePath);

  /// Deletes the file at [path]. Missing files are ignored.
  Future<void> delete(String path);
}

class LocalPhotoStorage implements PhotoStorage {
  LocalPhotoStorage({Future<Directory> Function()? baseDirectory})
    : _baseDirectory = baseDirectory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _baseDirectory;

  Future<Directory> _photoDirectory() async {
    final base = await _baseDirectory();
    return Directory('${base.path}${Platform.pathSeparator}photos')
        .create(recursive: true);
  }

  @override
  Future<String> save(String sourcePath) async {
    final dir = await _photoDirectory();
    final dot = sourcePath.lastIndexOf('.');
    final slash = sourcePath.lastIndexOf(Platform.pathSeparator);
    final extension = dot > slash ? sourcePath.substring(dot) : '.jpg';
    final target = '${dir.path}${Platform.pathSeparator}${newId()}$extension';
    await File(sourcePath).copy(target);
    return target;
  }

  @override
  Future<void> delete(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
