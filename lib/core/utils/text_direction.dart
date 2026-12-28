import 'package:flutter/widgets.dart' show TextDirection;
import 'package:intl/intl.dart' show Bidi;

/// The way a text written by someone reads: Arabic from the right, English
/// from the left, whatever language the app is in. Without it, an English
/// sentence in the Arabic app shows its full stop at the wrong end.
TextDirection directionOf(String text) =>
    Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;
