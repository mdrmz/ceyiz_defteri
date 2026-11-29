import 'package:ceyiz_defteri/data/photos/photo_picker.dart';
import 'package:ceyiz_defteri/data/photos/photo_storage.dart';

/// Keeps "files" in memory. Saved copies get paths like `/photos/1.jpg`.
class FakePhotoStorage implements PhotoStorage {
  final files = <String>{};
  final deleted = <String>[];
  var _next = 0;

  @override
  Future<String> save(String sourcePath) async {
    final path = '/photos/${++_next}.jpg';
    files.add(path);
    return path;
  }

  @override
  Future<void> delete(String path) async {
    files.remove(path);
    deleted.add(path);
  }
}

/// Returns queued results in order; null means the user cancelled. An
/// [Exception] in the queue is thrown instead.
class FakePhotoPicker implements PhotoPicker {
  final results = <Object?>[];
  final sources = <PhotoSource>[];

  @override
  Future<String?> pick(PhotoSource source) async {
    sources.add(source);
    final result = results.isEmpty ? '/cache/picked.jpg' : results.removeAt(0);
    if (result is Exception) throw result;
    return result as String?;
  }
}
