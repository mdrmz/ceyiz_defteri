import 'package:image_picker/image_picker.dart';

enum PhotoSource { camera, gallery }

/// Takes or picks a photo. The UI depends only on this interface so tests
/// can replace the system picker.
abstract interface class PhotoPicker {
  /// Returns the path of a compressed photo, or null when the user cancels.
  Future<String?> pick(PhotoSource source);
}

/// Picks photos with the system camera or gallery and compresses them to
/// at most [maxDimension] pixels on the long side at [quality] percent.
class SystemPhotoPicker implements PhotoPicker {
  SystemPhotoPicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  static const maxDimension = 1600.0;
  static const quality = 80;

  final ImagePicker _picker;

  @override
  Future<String?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: switch (source) {
        PhotoSource.camera => ImageSource.camera,
        PhotoSource.gallery => ImageSource.gallery,
      },
      maxWidth: maxDimension,
      maxHeight: maxDimension,
      imageQuality: quality,
    );
    return file?.path;
  }
}
