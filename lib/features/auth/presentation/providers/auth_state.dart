import 'package:pos_app/domain/entities/user_entity.dart';

/// Authentication status enum
enum AuthStatus {
  /// Initial state - checking auth
  initial,

  /// Not logged in
  unauthenticated,

  /// Logged in but hasn't completed onboarding
  authenticatedNoProfile,

  /// Logged in and completed onboarding
  authenticatedCompleted,

  /// Loading state
  loading,

  /// Error state
  error,
}

/// Authentication state class
class AuthState {
  final AuthStatus status;
  final UserEntity? user;
  final String? errorMessage;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.isLoading = false,
  });

  /// Initial state
  factory AuthState.initial() {
    return const AuthState(status: AuthStatus.initial);
  }

  /// Loading state
  factory AuthState.loading() {
    return const AuthState(status: AuthStatus.loading, isLoading: true);
  }

  /// Unauthenticated state
  factory AuthState.unauthenticated() {
    return const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Authenticated but no profile (needs onboarding)
  factory AuthState.authenticatedNoProfile(UserEntity user) {
    return AuthState(
      status: AuthStatus.authenticatedNoProfile,
      user: user,
    );
  }

  /// Authenticated and completed onboarding
  factory AuthState.authenticatedCompleted(UserEntity user) {
    return AuthState(
      status: AuthStatus.authenticatedCompleted,
      user: user,
    );
  }

  /// Error state
  factory AuthState.error(String message) {
    return AuthState(
      status: AuthStatus.error,
      errorMessage: message,
    );
  }

  /// Check if user is authenticated (with or without profile)
  bool get isAuthenticated =>
      status == AuthStatus.authenticatedNoProfile ||
      status == AuthStatus.authenticatedCompleted;

  /// Check if user needs onboarding
  bool get needsOnboarding => status == AuthStatus.authenticatedNoProfile;

  /// Check if user has completed onboarding
  bool get hasCompletedOnboarding => status == AuthStatus.authenticatedCompleted;

  /// Copy with new values
  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    String? errorMessage,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  String toString() {
    return 'AuthState(status: $status, user: ${user?.email}, isLoading: $isLoading)';
  }
}
