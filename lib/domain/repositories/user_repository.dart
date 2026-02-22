import 'package:pos_app/domain/entities/user_entity.dart';

/// Abstract repository interface for user operations
abstract class UserRepository {
  /// Get user by ID
  Future<UserEntity?> getUserById(String id);

  /// Get user by Google ID
  Future<UserEntity?> getUserByGoogleId(String googleId);

  /// Get user by email
  Future<UserEntity?> getUserByEmail(String email);

  /// Create or update user
  Future<void> saveUser(UserEntity user);

  /// Update user onboarding data
  Future<void> updateOnboardingData({
    required String userId,
    required String storeName,
    required String businessType,
    required String phone,
    required String address,
    String? logoPath,
  });

  /// Delete user
  Future<void> deleteUser(String id);

  /// Check if user exists by Google ID
  Future<bool> userExistsByGoogleId(String googleId);
}
