// The real SupabaseAuthRepository against a small fake auth server on this
// computer: sessions, expiry, logout, account switching and email links.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/features/auth/data/auth_links.dart';
import 'package:hobiverse/features/auth/data/repositories/auth_errors.dart';
import 'package:hobiverse/features/auth/data/repositories/auth_repository.dart';
import 'package:hobiverse/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Keeps the code of the email link in memory.
class _MemoryStorage extends GotrueAsyncStorage {
  final _items = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _items[key];

  @override
  Future<void> setItem({required String key, required String value}) async =>
      _items[key] = value;

  @override
  Future<void> removeItem({required String key}) async => _items.remove(key);
}

/// A session for [id] that lasts [seconds] from now, as the server sends it.
Map<String, dynamic> _session(String id, {int seconds = 3600}) {
  String part(Object json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final end = DateTime.now().millisecondsSinceEpoch ~/ 1000 + seconds;
  return {
    'access_token': '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
        '${part({'sub': id, 'exp': end})}.${part('sign')}',
    'token_type': 'bearer',
    'expires_in': seconds,
    'expires_at': end,
    'refresh_token': 'refresh-$id',
    'user': _user(id),
  };
}

Map<String, dynamic> _user(String id, {bool withIdentity = true}) => {
      'id': id,
      'aud': 'authenticated',
      'app_metadata': <String, dynamic>{},
      'user_metadata': <String, dynamic>{},
      'created_at': '2026-01-01T00:00:00Z',
      'identities': [
        if (withIdentity)
          {
            'id': id,
            'user_id': id,
            'identity_id': id,
            'provider': 'email',
            'identity_data': <String, dynamic>{},
            'created_at': '2026-01-01T00:00:00Z',
            'last_sign_in_at': '2026-01-01T00:00:00Z',
          },
      ],
    };

void main() {
  late HttpServer server;
  late SupabaseClient client;
  late SupabaseAuthRepository repository;
  late List<Uri> requests;
  // What the server answers next: a status code and a body.
  late (int, Map<String, dynamic>) answer;

  setUp(() async {
    // Screen tests block the network; this file talks to its own fake server.
    final blocked = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = blocked);
    requests = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      requests.add(request.uri);
      await request.drain<void>();
      request.response.statusCode = answer.$1;
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode(answer.$2));
      await request.response.close();
    });
    client = SupabaseClient(
      'http://127.0.0.1:${server.port}',
      'test-key',
      authOptions: AuthClientOptions(
        autoRefreshToken: false,
        pkceAsyncStorage: _MemoryStorage(),
      ),
    );
    repository = SupabaseAuthRepository(client);
  });

  tearDown(() async {
    repository.dispose();
    await client.dispose();
    await server.close(force: true);
  });

  // Signs in as [id] through the fake server.
  Future<void> signInAs(String id) {
    answer = (200, _session(id));
    return repository.signIn(email: '$id@hobiverse.test', password: 'secret1');
  }

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  test('switching accounts never brings the old account back', () async {
    await signInAs('one');
    answer = (200, {});
    await repository.signOut();
    expect(repository.currentUserId, isNull);

    // The app's state restarts here, with a new repository.
    final second = SupabaseAuthRepository(client);
    addTearDown(second.dispose);
    final seen = <String?>[];
    second.authChanges().listen(seen.add);
    await settle();
    expect(seen, isNot(contains('one')));

    await signInAs('two');
    await settle();
    expect(seen.last, 'two');
    expect(seen, isNot(contains('one')));
  });

  test('a saved session that is too old is renewed by itself', () async {
    await client.auth
        .setInitialSession(jsonEncode(_session('one', seconds: -60)));
    answer = (200, _session('one'));
    final session = await client.auth.getSession();
    expect(session!.isExpired, isFalse);
    expect(requests.single.queryParameters['grant_type'], 'refresh_token');
    expect(repository.currentUserId, 'one');
    expect(repository.notice, isNull);
  });

  test('a session that cannot be renewed signs out and says why', () async {
    await client.auth
        .setInitialSession(jsonEncode(_session('one', seconds: -60)));
    final seen = <String?>[];
    repository.authChanges().listen(seen.add);
    answer =
        (400, {'error_code': 'refresh_token_not_found', 'msg': 'Not found'});
    await expectLater(client.auth.getSession(), throwsA(isA<AuthException>()));
    await settle();
    expect(seen.last, isNull);
    expect(repository.notice, AuthNotice.sessionExpired);

    // The restarted app still knows, until the next sign in.
    final second = SupabaseAuthRepository(client);
    addTearDown(second.dispose);
    await settle();
    expect(second.notice, AuthNotice.sessionExpired);
    await signInAs('one');
    await settle();
    expect(second.notice, isNull);
  });

  test('logging out works when the server cannot be reached', () async {
    await signInAs('one');
    answer = (503, {});
    await repository.signOut();
    await settle();
    expect(repository.currentUserId, isNull);
    expect(repository.notice, isNull);
  });

  test('signing up waits for the email, unless it has an account', () async {
    Future<bool> signUp() => repository.signUp(
          email: 'new@hobiverse.test',
          password: 'secret1',
          username: 'new',
          fullName: 'New',
        );
    answer = (200, _user('new'));
    expect(await signUp(), isFalse);
    expect(requests.last.queryParameters['redirect_to'], phoneAuthLink);

    answer = (200, _user('new', withIdentity: false));
    expect(signUp, throwsA(predicate((e) => '$e'.contains('already has'))));
  });

  test('sending the link again, and too often', () async {
    answer = (200, {});
    await repository.resendConfirmation(' new@hobiverse.test ');
    expect(requests.last.path, endsWith('/resend'));
    expect(requests.last.queryParameters['redirect_to'], phoneAuthLink);

    answer =
        (429, {'error_code': 'over_email_send_rate_limit', 'msg': 'Slow down'});
    expect(
      () => repository.resendConfirmation('new@hobiverse.test'),
      throwsA(predicate((e) => '$e'.contains('Too many emails'))),
    );
  });

  test('an email link that fails says what to do', () async {
    // The exact address Supabase sends people to for an old or used link.
    final expired = Uri.parse(
      'http://localhost:5050/#error=access_denied&error_code=otp_expired'
      '&error_description=Email+link+is+invalid+or+has+expired&sb=',
    );
    Object? error;
    try {
      await client.auth.getSessionFromUrl(expired);
    } catch (e) {
      error = e;
    }
    expect(noticeForLinkError(error!), AuthNotice.linkExpired);

    // A good link in another browser: confirmed, but not signed in.
    try {
      await client.auth
          .getSessionFromUrl(Uri.parse('http://localhost:5050/?code=abc'));
    } catch (e) {
      error = e;
    }
    expect(noticeForLinkError(error), AuthNotice.emailConfirmed);
    expect(noticeForLinkError(Exception('no connection')), isNull);
  });

  test('the link returns to the address the app runs on', () {
    final page = Uri.parse('http://localhost:5050/?code=1#/login');
    expect(confirmationRedirect(isWeb: true, page: page),
        'http://localhost:5050/');
    expect(confirmationRedirect(isWeb: false), phoneAuthLink);
  });
}
