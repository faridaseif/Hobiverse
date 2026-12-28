// Owner: M4. Where the link in a confirmation email brings people back to.
import 'package:flutter/foundation.dart';

/// The app's own link on phones. AndroidManifest.xml and Info.plist open the
/// app for it, and Supabase must have it in its list of redirect URLs.
const phoneAuthLink = 'com.hobiverse.hobiverse://confirm';

/// The page to open after the link is clicked: in a browser, the address the
/// app is running on now (so not a fixed port); on a phone, the app itself.
String confirmationRedirect({bool isWeb = kIsWeb, Uri? page}) {
  if (!isWeb) return phoneAuthLink;
  return (page ?? Uri.base).resolve('.').toString();
}
