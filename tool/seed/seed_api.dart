// A small admin client for tool/seed.dart. It has no update-everything or
// delete method on purpose: the seed only adds rows.
import 'dart:convert';
import 'dart:io';

/// Reads NAME=value lines, ignoring comments.
Map<String, String> readEnv(String path) {
  final values = <String, String>{};
  for (final line in File(path).readAsLinesSync()) {
    final at = line.indexOf('=');
    if (line.trimLeft().startsWith('#') || at < 1) continue;
    values[line.substring(0, at).trim()] = line.substring(at + 1).trim();
  }
  return values;
}

/// Calls the project's REST, Auth and Storage APIs with the secret key.
class SeedApi {
  /// [url] is the project URL. The key is never printed.
  SeedApi(this.url, this._key);
  final String url;
  final String _key;
  final _http = HttpClient();

  // Sends one request and returns the decoded answer.
  Future<dynamic> _send(String method, String path,
      {Object? json, List<int>? bytes, bool ignoreExisting = false}) async {
    final request = await _http.openUrl(method, Uri.parse('$url$path'));
    request.headers.set('apikey', _key);
    if (bytes != null) {
      request.headers.set('content-type', 'image/jpeg');
      request.add(bytes);
    } else if (json != null) {
      request.headers.set('content-type', 'application/json');
      request.add(utf8.encode(jsonEncode(json)));
    }
    final response = await request.close();
    final text = await utf8.decodeStream(response);
    if (response.statusCode >= 400) {
      if (ignoreExisting && text.contains('Duplicate')) return null;
      throw Exception('$method ${path.split('?').first}: '
          '${response.statusCode} $text');
    }
    return text.isEmpty ? null : jsonDecode(text);
  }

  /// Every row of [table] with the chosen [columns].
  Future<List<Map<String, dynamic>>> read(String table, String columns) async {
    final all = <Map<String, dynamic>>[];
    while (true) {
      final page = await _send('GET',
          '/rest/v1/$table?select=$columns&order=$columns&limit=1000&offset=${all.length}');
      all.addAll((page as List).cast<Map<String, dynamic>>());
      if (page.length < 1000) return all;
    }
  }

  /// Adds rows. Fails, and adds none of them, if any already exists.
  Future<void> insert(String table, List<Map<String, dynamic>> rows) =>
      _send('POST', '/rest/v1/$table', json: rows);

  /// Changes only the rows matching [filter], which must name them exactly.
  Future<void> change(String table, String filter, Map<String, dynamic> to) {
    if (!filter.contains('id=eq.')) throw Exception('Unsafe filter: $filter');
    return _send('PATCH', '/rest/v1/$table?$filter', json: to);
  }

  /// All accounts (id, email, app_metadata).
  Future<List<Map<String, dynamic>>> accounts() async {
    final all = <Map<String, dynamic>>[];
    for (var page = 1;; page++) {
      final answer =
          await _send('GET', '/auth/v1/admin/users?per_page=200&page=$page');
      final users = ((answer as Map)['users'] as List).cast<Map>();
      all.addAll([for (final user in users) user.cast<String, dynamic>()]);
      if (users.length < 200) return all;
    }
  }

  /// Creates a confirmed account without sending an email. Returns its id.
  Future<String> createAccount(
      String email, String password, Map<String, dynamic> data) async {
    final user = await _send('POST', '/auth/v1/admin/users', json: {
      'email': email,
      'password': password,
      'email_confirm': true,
      'user_metadata': data,
    });
    return (user as Map)['id'] as String;
  }

  /// Records on a sample account that the seed finished.
  Future<void> markSeeded(String userId) =>
      _send('PUT', '/auth/v1/admin/users/$userId', json: {
        'app_metadata': {'hobiverse_seeded': true},
      });

  /// Uploads a photo, or keeps the one that is already there.
  Future<void> upload(String bucket, String path, String file) =>
      _send('POST', '/storage/v1/object/$bucket/$path',
          bytes: File(file).readAsBytesSync(), ignoreExisting: true);

  /// Lets the program exit.
  void close() => _http.close();
}
