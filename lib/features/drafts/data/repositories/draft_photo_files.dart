// Owner: M2.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// Reads picked photos and turns stored ones back into something the forms can
/// show and upload. Picked files are temporary (a browser forgets them when the
/// page reloads), so a draft keeps the photo itself.
class DraftPhotoFiles {
  /// The bytes of the picked photo at [path].
  Future<Uint8List> read(String path) => XFile(path).readAsBytes();

  /// Makes the stored photo usable again and returns its new path.
  Future<String> restore(Uint8List bytes, String name) async {
    if (kIsWeb) return XFile.fromData(bytes).path;
    final folder = await Directory.systemTemp.createTemp('draft');
    final file = File('${folder.path}/$name.jpg');
    await file.writeAsBytes(bytes);
    return file.path;
  }
}
