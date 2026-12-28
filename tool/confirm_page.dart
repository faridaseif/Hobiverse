// Prepares the page that confirms email addresses (confirm_page/):
//
//   dart tool/confirm_page.dart    writes build/confirm_page, ready to upload
//
// It adds the Supabase address and the publishable key from .env. Both are
// public: the app itself contains them too.
import 'dart:convert';
import 'dart:io';

/// Copies the page and writes its config and security headers.
void main() {
  final env = <String, String>{};
  for (final line in File('.env').readAsLinesSync()) {
    final at = line.indexOf('=');
    if (at > 0 && !line.trim().startsWith('#')) {
      env[line.substring(0, at).trim()] = line.substring(at + 1).trim();
    }
  }
  final url = (env['SUPABASE_URL'] ?? '').replaceAll(RegExp(r'/+$'), '');
  final key = env['SUPABASE_PUBLISHABLE_KEY'] ?? '';
  // A secret key must never reach a public page.
  if (url.isEmpty || !_isPublic(key)) {
    stderr.writeln('SUPABASE_URL or the publishable key in .env is not right.');
    exit(1);
  }

  final target = Directory('build/confirm_page');
  if (target.existsSync()) target.deleteSync(recursive: true);
  target.createSync(recursive: true);
  for (final name in ['index.html', 'style.css', 'confirm.js']) {
    File('confirm_page/$name').copySync('${target.path}/$name');
  }
  File('${target.path}/config.js').writeAsStringSync(
    'window.HOBIVERSE_CONFIG = ${jsonEncode({'url': url, 'key': key})};\n',
  );
  // Cloudflare Pages reads this file: only our own files and Supabase.
  File('${target.path}/_headers').writeAsStringSync('''
/*
  Content-Security-Policy: default-src 'none'; script-src 'self'; style-src 'self'; img-src data:; connect-src $url; base-uri 'none'; form-action 'none'; frame-ancestors 'none'
  Referrer-Policy: no-referrer
  X-Content-Type-Options: nosniff
  Strict-Transport-Security: max-age=31536000
  X-Robots-Tag: noindex
  Cache-Control: no-cache
''');
  stdout.writeln('Ready: build/confirm_page');
}

// True for a publishable key, or an old "anon" one.
bool _isPublic(String key) {
  if (key.startsWith('sb_publishable_')) return true;
  final parts = key.split('.');
  if (parts.length != 3) return false;
  final claims = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
  return (jsonDecode(claims) as Map)['role'] == 'anon';
}
