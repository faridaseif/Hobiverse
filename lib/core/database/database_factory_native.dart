import 'package:sqflite/sqflite.dart';

/// On Android and iOS: the real SQLite that is built into the phone.
DatabaseFactory localDatabaseFactory() => databaseFactory;
