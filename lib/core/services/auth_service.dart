import 'package:firebase_auth/firebase_auth.dart';

/// Thin wrapper over [FirebaseAuth] for email/password authentication.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Emits the signed-in user (or null) and updates on sign-in/out.
  Stream<User?> get authState => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> register(String email, String password) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();
}

/// Maps a [FirebaseAuthException] to a user-facing message.
String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'That email address looks invalid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      case 'operation-not-allowed':
      case 'configuration-not-found':
        return 'Email/password sign-in is not enabled for this project yet.';
      default:
        final msg = error.message ?? '';
        if (msg.contains('CONFIGURATION_NOT_FOUND')) {
          return 'Email/password sign-in is not enabled for this project yet.';
        }
        return msg.isEmpty ? 'Authentication failed. Please try again.' : msg;
    }
  }
  return 'Something went wrong. Please try again.';
}
