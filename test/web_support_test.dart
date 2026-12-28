import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/utils/photo_upload.dart';
import 'package:hobiverse/core/widgets/phone_frame.dart';
import 'package:material_ui/material_ui.dart';

/// Web support: photo types and the phone-sized frame.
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

  // Shows the frame in a window this wide and returns the width the app gets.
  Future<double> widthIn(WidgetTester tester, double window, bool web) async {
    tester.view.physicalSize = Size(window, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late double seen;
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => PhoneFrame(isWeb: web, child: child!),
      home: Builder(builder: (context) {
        seen = MediaQuery.sizeOf(context).width;
        return const SizedBox.expand(key: Key('app'));
      }),
    ));
    expect(tester.getSize(find.byKey(const Key('app'))).width, seen);
    return seen;
  }

  testWidgets('a wide browser shows a phone; everything else is unchanged',
      (tester) async {
    expect(await widthIn(tester, 1400, true), 430);
    expect(await widthIn(tester, 390, true), 390);
    expect(await widthIn(tester, 1400, false), 1400); // a tablet
  });
}
