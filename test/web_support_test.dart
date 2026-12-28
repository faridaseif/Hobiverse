import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/utils/photo_upload.dart';

/// Web support: the photo types.
void main() {
  // A fake file: these first bytes, then zeros.
  Uint8List file(List<int> start) =>
      Uint8List.fromList([...start, ...List.filled(20, 0)]);

  test('finds the photo type from the bytes, not the name', () {
    expect(photoExtension(file([0xFF, 0xD8, 0xFF])), 'jpg');
    expect(photoExtension(file([0x89, 0x50, 0x4E, 0x47])), 'png');
    expect(
      photoExtension(
          file([...'RIFF'.codeUnits, 1, 2, 3, 4, ...'WEBP'.codeUnits])),
      'webp',
    );
    expect(() => photoExtension(file('GIF89a'.codeUnits)), throwsException);
    expect(() => photoExtension(Uint8List(0)), throwsException);
  });
}
