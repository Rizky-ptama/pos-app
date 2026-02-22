import 'package:google_sign_in/google_sign_in.dart';

/// Result of Google Sign-In operation
class GoogleSignInResult {
  final bool success;
  final String? googleId;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final String? errorMessage;

  const GoogleSignInResult({
    required this.success,
    this.googleId,
    this.email,
    this.displayName,
    this.photoUrl,
    this.errorMessage,
  });

  factory GoogleSignInResult.success({
    required String googleId,
    required String email,
    required String displayName,
    String? photoUrl,
  }) {
    return GoogleSignInResult(
      success: true,
      googleId: googleId,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
    );
  }

  factory GoogleSignInResult.failure(String errorMessage) {
    return GoogleSignInResult(
      success: false,
      errorMessage: errorMessage,
    );
  }
}

/// Service for handling Google Sign-In
class GoogleSignInService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'profile',
    ],
  );

  /// Sign in with Google
  Future<GoogleSignInResult> signIn() async {
    try {
      // Sign out first to ensure account picker is shown
      await _googleSignIn.signOut();

      final account = await _googleSignIn.signIn();

      if (account == null) {
        return GoogleSignInResult.failure('Login dibatalkan');
      }

      return GoogleSignInResult.success(
        googleId: account.id,
        email: account.email,
        displayName: account.displayName ?? account.email.split('@').first,
        photoUrl: account.photoUrl,
      );
    } catch (e) {
      return GoogleSignInResult.failure('Gagal login: ${e.toString()}');
    }
  }

  /// Sign out from Google
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      // Ignore sign out errors
    }
  }

  /// Check if user is currently signed in
  Future<bool> isSignedIn() async {
    return _googleSignIn.isSignedIn();
  }

  /// Get current signed in account
  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;

  /// Disconnect (revoke access)
  Future<void> disconnect() async {
    try {
      await _googleSignIn.disconnect();
    } catch (e) {
      // Ignore disconnect errors
    }
  }
}
