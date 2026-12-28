import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// In the browser: the same SQLite as WebAssembly, saved in the browser's own
/// storage. It needs web/sqlite3.wasm and web/sqflite_sw.js.
DatabaseFactory localDatabaseFactory() => databaseFactoryFfiWeb;
