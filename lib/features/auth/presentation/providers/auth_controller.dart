import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/constants/app_constants.dart';
import 'package:pos_app/core/database/database_service.dart';
import 'package:pos_app/data/datasources/user_local_datasource.dart';
import 'package:pos_app/data/models/user_model.dart';
import 'package:pos_app/data/repositories/user_repository_impl.dart';
import 'package:pos_app/domain/entities/user_entity.dart';
import 'package:pos_app/domain/repositories/user_repository.dart';
import 'package:pos_app/features/auth/data/google_signin_service.dart';
import 'package:pos_app/features/auth/presentation/providers/auth_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Provider for GoogleSignInService
final googleSignInServiceProvider = Provider<GoogleSignInService>((ref) {
  return GoogleSignInService();
});

/// Provider for UserLocalDataSource
final userLocalDataSourceProvider = Provider<UserLocalDataSource>((ref) {
  return UserLocalDataSource(DatabaseService());
});

/// Provider for UserRepository
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final localDataSource = ref.watch(userLocalDataSourceProvider);
  return UserRepositoryImpl(localDataSource);
});

/// Provider for SharedPreferences
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main.dart');
});

/// Auth Controller StateNotifier
class AuthController extends StateNotifier<AuthState> {
  final GoogleSignInService _googleSignInService;
  final UserRepository _userRepository;
  final SharedPreferences _prefs;
  final Uuid _uuid = const Uuid();

  AuthController({
    required GoogleSignInService googleSignInService,
    required UserRepository userRepository,
    required SharedPreferences prefs,
  })  : _googleSignInService = googleSignInService,
        _userRepository = userRepository,
        _prefs = prefs,
        super(AuthState.initial()) {
    _checkAuthStatus();
  }

  /// Check initial auth status on app start
  Future<void> _checkAuthStatus() async {
    state = AuthState.loading();

    try {
      final isLoggedIn = _prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;

      if (!isLoggedIn) {
        state = AuthState.unauthenticated();
        return;
      }

      final userId = _prefs.getString(AppConstants.keyUserId);
      if (userId == null) {
        state = AuthState.unauthenticated();
        return;
      }

      // Get user from database
      final user = await _userRepository.getUserById(userId);
      if (user == null) {
        await _clearSession();
        state = AuthState.unauthenticated();
        return;
      }

      // Check if user has completed onboarding
      if (user.hasCompletedOnboarding) {
        state = AuthState.authenticatedCompleted(user);
      } else {
        state = AuthState.authenticatedNoProfile(user);
      }
    } catch (e) {
      state = AuthState.error('Gagal memeriksa status login: ${e.toString()}');
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    state = AuthState.loading();

    try {
      // Call Google Sign In
      final result = await _googleSignInService.signIn();

      if (!result.success) {
        state = AuthState.error(result.errorMessage ?? 'Login gagal');
        return false;
      }

      // Check if user already exists
      var user = await _userRepository.getUserByGoogleId(result.googleId!);
      bool isNewUser = false;

      if (user == null) {
        // Create new user
        isNewUser = true;
        final newUser = UserModel.fromGoogleSignIn(
          id: _uuid.v4(),
          googleId: result.googleId!,
          name: result.displayName!,
          email: result.email!,
          photoUrl: result.photoUrl,
        );

        await _userRepository.saveUser(newUser);
        user = newUser;
      }

      // Save session
      await _saveSession(user);

      // Set auth state based on onboarding status
      if (user.hasCompletedOnboarding) {
        state = AuthState.authenticatedCompleted(user);
      } else {
        state = AuthState.authenticatedNoProfile(user);
      }

      return true;
    } catch (e) {
      state = AuthState.error('Login gagal: ${e.toString()}');
      return false;
    }
  }

  /// Complete onboarding
  Future<bool> completeOnboarding({
    required String storeName,
    required String businessType,
    required String phone,
    required String address,
    String? logoPath,
  }) async {
    if (state.user == null) {
      state = AuthState.error('User tidak ditemukan');
      return false;
    }

    state = state.copyWith(isLoading: true);

    try {
      // Update user in database
      await _userRepository.updateOnboardingData(
        userId: state.user!.id,
        storeName: storeName,
        businessType: businessType,
        phone: phone,
        address: address,
        logoPath: logoPath,
      );

      // Get updated user
      final updatedUser = await _userRepository.getUserById(state.user!.id);
      if (updatedUser == null) {
        state = AuthState.error('Gagal memperbarui data');
        return false;
      }

      // Update session
      await _prefs.setBool(AppConstants.keyHasCompletedOnboarding, true);

      state = AuthState.authenticatedCompleted(updatedUser);
      return true;
    } catch (e) {
      state = AuthState.error('Gagal menyimpan data: ${e.toString()}');
      return false;
    }
  }

  /// Sign in as Demo/Guest user (for development/testing)
  Future<bool> signInAsDemo() async {
    state = AuthState.loading();

    try {
      const demoGoogleId = 'demo_user_001';

      // Check if demo user already exists
      var user = await _userRepository.getUserByGoogleId(demoGoogleId);

      if (user == null) {
        // Create demo user
        final newUser = UserModel.fromGoogleSignIn(
          id: _uuid.v4(),
          googleId: demoGoogleId,
          name: 'Demo User',
          email: 'demo@pos-app.local',
          photoUrl: null,
        );

        await _userRepository.saveUser(newUser);
        user = newUser;
      }

      // Save session
      await _saveSession(user);

      // Set auth state based on onboarding status
      if (user.hasCompletedOnboarding) {
        state = AuthState.authenticatedCompleted(user);
      } else {
        state = AuthState.authenticatedNoProfile(user);
      }

      return true;
    } catch (e) {
      state = AuthState.error('Demo login gagal: ${e.toString()}');
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    state = AuthState.loading();

    try {
      await _googleSignInService.signOut();
      await _clearSession();
      state = AuthState.unauthenticated();
    } catch (e) {
      // Even if sign out fails, clear local session
      await _clearSession();
      state = AuthState.unauthenticated();
    }
  }

  /// Save session to SharedPreferences
  Future<void> _saveSession(UserEntity user) async {
    await _prefs.setBool(AppConstants.keyIsLoggedIn, true);
    await _prefs.setString(AppConstants.keyUserId, user.id);
    await _prefs.setString(AppConstants.keyUserGoogleId, user.googleId);
    await _prefs.setString(AppConstants.keyUserEmail, user.email);
    await _prefs.setString(AppConstants.keyUserName, user.name);
    if (user.photoUrl != null) {
      await _prefs.setString(AppConstants.keyUserPhoto, user.photoUrl!);
    }
    await _prefs.setBool(
      AppConstants.keyHasCompletedOnboarding,
      user.hasCompletedOnboarding,
    );
  }

  /// Clear session from SharedPreferences
  Future<void> _clearSession() async {
    await _prefs.setBool(AppConstants.keyIsLoggedIn, false);
    await _prefs.remove(AppConstants.keyUserId);
    await _prefs.remove(AppConstants.keyUserGoogleId);
    await _prefs.remove(AppConstants.keyUserEmail);
    await _prefs.remove(AppConstants.keyUserName);
    await _prefs.remove(AppConstants.keyUserPhoto);
    await _prefs.remove(AppConstants.keyHasCompletedOnboarding);
  }

  /// Refresh user data from database
  Future<void> refreshUser() async {
    if (state.user == null) return;

    try {
      final user = await _userRepository.getUserById(state.user!.id);
      if (user != null) {
        if (user.hasCompletedOnboarding) {
          state = AuthState.authenticatedCompleted(user);
        } else {
          state = AuthState.authenticatedNoProfile(user);
        }
      }
    } catch (e) {
      // Ignore refresh errors
    }
  }
}

/// Provider for AuthController
final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  final googleSignInService = ref.watch(googleSignInServiceProvider);
  final userRepository = ref.watch(userRepositoryProvider);
  final prefs = ref.watch(sharedPreferencesProvider);

  return AuthController(
    googleSignInService: googleSignInService,
    userRepository: userRepository,
    prefs: prefs,
  );
});

/// Provider for current user
final currentUserProvider = Provider<UserEntity?>((ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.user;
});

/// Provider to check if user is authenticated
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.isAuthenticated;
});

/// Provider to check if user needs onboarding
final needsOnboardingProvider = Provider<bool>((ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.needsOnboarding;
});
