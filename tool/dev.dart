// One command for everyday work, whatever Flutter version you have:
//
//   dart tool/dev.dart setup    install the exact locked packages
//   dart tool/dev.dart chrome   run the app in Chrome (r = reload, q = quit)
//   dart tool/dev.dart serve    for any browser, at localhost:5050 (no reload)
//   dart tool/dev.dart phone    run on a connected Android phone
//   dart tool/dev.dart apk      build a file to install on Android phones
//   dart tool/dev.dart l10n     regenerate texts after editing an .arb file
//   dart tool/dev.dart check    format, analyze and test
//
// Some Flutter versions rewrite files while they run. This puts them back, so
// they never end up in a commit.
import 'dart:convert';
import 'dart:io';

const _texts = 'lib/l10n/app_localizations.dart';
const _marker =
    "/// A list of this localizations delegate's supported locales.";
const _guarded = ['analysis_options.yaml', 'pubspec.lock'];

/// Runs the chosen command and exits with its result.
Future<void> main(List<String> args) async {
  final command = args.isEmpty ? '' : args.first;
  final extra = args.skip(1).toList();
  final before = {
    for (final path in _guarded) path: File(path).readAsStringSync(),
  };
  var code = 0;
  switch (command) {
    case 'setup':
      code = await _run('flutter', ['pub', 'get', '--enforce-lockfile']);
    case 'chrome':
      // A fixed port keeps your saved language and theme between runs.
      code = await _run('flutter',
          ['run', '-d', 'chrome', '--no-pub', '--web-port=5050', ...extra]);
    case 'serve':
      // Release, because debug mode shows a blank page without a debugger.
      code = await _run('flutter', [
        'run',
        '-d',
        'web-server',
        '--release',
        '--no-pub',
        '--web-port=5050',
        ...extra
      ]);
    case 'phone':
      code = await _run('flutter', ['run', '--no-pub', ...extra]);
    case 'apk':
      code = await _run('flutter', [
        'build',
        'apk',
        '--release', // small and smooth, also on phones with little memory
        '--no-pub',
        '--target-platform',
        'android-arm,android-arm64', // older 32-bit phones and newer ones
        ...extra
      ]);
    case 'l10n':
      code = await _run('flutter', ['gen-l10n']);
    case 'check':
      code = await _run('dart', ['format', 'lib', 'test', 'tool']);
      if (code == 0) code = await _run('flutter', ['analyze', '--no-pub']);
      if (code == 0) {
        code = await _run('flutter', ['test', '--no-pub', ...extra]);
      }
    default:
      stdout.writeln(
          'Use: dart tool/dev.dart setup|chrome|serve|phone|apk|l10n|check');
      code = 64;
  }
  before.forEach((path, text) {
    if (File(path).readAsStringSync() != text) {
      File(path).writeAsStringSync(text);
    }
  });
  await _restoreHeader();
  exit(code);
}

// Some antivirus programs check https with their own certificate, which only
// Windows knows. This lets the Android build trust what Windows trusts; the
// certificates are still checked.
final _environment = {
  if (Platform.isWindows)
    'JAVA_TOOL_OPTIONS': '-Djavax.net.ssl.trustStoreType=Windows-ROOT',
};

// Runs a program in this terminal and waits for it.
Future<int> _run(String program, List<String> args) async {
  stdout.writeln('> $program ${args.join(' ')}');
  final process = await Process.start(program, args,
      runInShell: true,
      environment: _environment,
      mode: ProcessStartMode.inheritStdio);
  return process.exitCode;
}

// Keeps the new texts but puts back the committed imports and delegates.
Future<void> _restoreHeader() async {
  final saved =
      await Process.run('git', ['show', 'HEAD:$_texts'], stdoutEncoding: utf8);
  final old = (saved.stdout as String).replaceAll('\r\n', '\n');
  final now = File(_texts).readAsStringSync().replaceAll('\r\n', '\n');
  final oldEnd = old.indexOf(_marker);
  final nowEnd = now.indexOf(_marker);
  if (saved.exitCode != 0 || oldEnd < 0 || nowEnd < 0) return;
  final fixed = old.substring(0, oldEnd) + now.substring(nowEnd);
  if (fixed != now) File(_texts).writeAsStringSync(fixed);
}
