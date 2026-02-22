import 'package:pos_app/core/database/database_service.dart';
import 'package:pos_app/data/models/user_model.dart';
import 'package:sqflite/sqflite.dart';

/// Local data source for user operations using SQLite
class UserLocalDataSource {
  final DatabaseService _databaseService;

  UserLocalDataSource(this._databaseService);

  /// Insert a new user
  Future<void> insertUser(UserModel user) async {
    final db = await _databaseService.database;
    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get user by ID
  Future<UserModel?> getUserById(String id) async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  /// Get user by Google ID
  Future<UserModel?> getUserByGoogleId(String googleId) async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'users',
      where: 'google_id = ?',
      whereArgs: [googleId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  /// Get user by email
  Future<UserModel?> getUserByEmail(String email) async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  /// Update user
  Future<void> updateUser(UserModel user) async {
    final db = await _databaseService.database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  /// Update user onboarding data
  Future<void> updateOnboardingData({
    required String userId,
    required String storeName,
    required String businessType,
    required String phone,
    required String address,
    String? logoPath,
  }) async {
    final db = await _databaseService.database;
    await db.update(
      'users',
      {
        'store_name': storeName,
        'business_type': businessType,
        'phone': phone,
        'address': address,
        'logo_path': logoPath,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// Delete user
  Future<void> deleteUser(String id) async {
    final db = await _databaseService.database;
    await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get all users
  Future<List<UserModel>> getAllUsers() async {
    final db = await _databaseService.database;
    final maps = await db.query('users');
    return maps.map((map) => UserModel.fromMap(map)).toList();
  }

  /// Check if user exists by Google ID
  Future<bool> userExistsByGoogleId(String googleId) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'users',
      where: 'google_id = ?',
      whereArgs: [googleId],
      limit: 1,
    );
    return result.isNotEmpty;
  }
}
