// Owner: M4.
import 'package:intl/intl.dart' as intl;

/// "14:05" for today, "Mon" within a week, else "12 Dec", in [locale].
String chatTime(DateTime time, String locale) {
  final now = DateTime.now();
  final sameDay =
      time.year == now.year && time.month == now.month && time.day == now.day;
  if (sameDay) return intl.DateFormat.Hm(locale).format(time);
  if (now.difference(time).inDays < 7) {
    return intl.DateFormat.E(locale).format(time);
  }
  return intl.DateFormat.MMMd(locale).format(time);
}
