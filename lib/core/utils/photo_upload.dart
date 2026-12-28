// Reads and uploads picked photos the same way on Android, iOS and the web.
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The file extension for a photo, found from its first bytes. In the browser
/// a picked photo is a link without a name, so the path can't be used.
/// Throws when it isn't a JPEG, PNG or WebP, the types our buckets accept.
String photoExtension(Uint8List bytes) {
  if (bytes.length > 12) {
    if (bytes[0] == 0xFF && bytes[1] == 0xD8) return 'jpg';
    if (bytes[0] == 0x89 && bytes[1] == 0x50) return 'png';
    final start = String.fromCharCodes(bytes.sublist(0, 4));
    final kind = String.fromCharCodes(bytes.sublist(8, 12));
    if (start == 'RIFF' && kind == 'WEBP') return 'webp';
  }
  throw Exception('Use a JPEG, PNG or WebP photo');
}

/// Uploads the photo at [filePath] to [bucket] as [pathWithoutExtension] plus
/// the right extension. Returns the full object path.
Future<String> uploadPhoto(
  SupabaseClient client,
  String bucket,
  String pathWithoutExtension,
  String filePath,
) async {
  final bytes = await XFile(filePath).readAsBytes();
  final extension = photoExtension(bytes);
  final path = '$pathWithoutExtension.$extension';
  final type = extension == 'jpg' ? 'image/jpeg' : 'image/$extension';
  await client.storage.from(bucket).uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(contentType: type),
      );
  return path;
}
