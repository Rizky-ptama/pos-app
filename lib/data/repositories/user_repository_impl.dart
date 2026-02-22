import 'package:pos_app/data/datasources/user_local_datasource.dart';
import 'package:pos_app/data/models/user_model.dart';
import 'package:pos_app/domain/entities/user_entity.dart';
import 'package:pos_app/domain/repositories/user_repository.dart';

/// Implementation of UserRepository using local SQLite database
class UserRepositoryImpl implements UserRepository {
  final UserLocalDataSource _localDataSource;

  UserRepositoryImpl(this._localDataSource);

  @override
  Future<UserEntity?> getUserById(String id) async {
    final user = await _localDataSource.getUserById(id);
    return user;
  }

  @override
  Future<UserEntity?> getUserByGoogleId(String googleId) async {
    final user = await _localDataSource.getUserByGoogleId(googleId);
    return user;
  }

  @override
  Future<UserEntity?> getUserByEmail(String email) async {
    final user = await _localDataSource.getUserByEmail(email);
    return user;
  }

  @override
  Future<void> saveUser(UserEntity user) async {
    final userModel = UserModel.fromEntity(user);
    await _localDataSource.insertUser(userModel);
  }

  @override
  Future<void> updateOnboardingData({
    required String userId,
    required String storeName,
    required String businessType,
    required String phone,
    required String address,
    String? logoPath,
  }) async {
    await _localDataSource.updateOnboardingData(
      userId: userId,
      storeName: storeName,
      businessType: businessType,
      phone: phone,
      address: address,
      logoPath: logoPath,
    );
  }

  @override
  Future<void> deleteUser(String id) async {
    await _localDataSource.deleteUser(id);
  }

  @override
  Future<bool> userExistsByGoogleId(String googleId) async {
    return await _localDataSource.userExistsByGoogleId(googleId);
  }
}
