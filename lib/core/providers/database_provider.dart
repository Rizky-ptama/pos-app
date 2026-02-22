import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_service.dart';

/// Provider for DatabaseService instance
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

/// Provider for Database instance (async)
final databaseProvider = FutureProvider<Database>((ref) async {
  final databaseService = ref.watch(databaseServiceProvider);
  return databaseService.database;
});

/// Provider to check if database is initialized
final isDatabaseInitializedProvider = FutureProvider<bool>((ref) async {
  try {
    await ref.watch(databaseProvider.future);
    return true;
  } catch (e) {
    return false;
  }
});
