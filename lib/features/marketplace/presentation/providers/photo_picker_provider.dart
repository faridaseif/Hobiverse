// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Opens the camera or gallery. Tests replace it with a fake.
final photoPickerProvider = Provider<PhotoPicker>((ref) => PhotoPicker());

/// Picks compressed photos with image_picker.
class PhotoPicker {
  /// The file paths of at most [room] photos; empty if the user cancels.
  Future<List<String>> pick(ImageSource source, int room) async {
    final picker = ImagePicker();
    if (source == ImageSource.camera) {
      final photo = await picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1080,
      );
      return [if (photo != null) photo.path];
    }
    final photos = await picker.pickMultiImage(
      imageQuality: 70,
      maxWidth: 1080,
    );
    return [for (final photo in photos.take(room)) photo.path];
  }
}
