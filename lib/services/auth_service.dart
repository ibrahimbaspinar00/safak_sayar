import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

abstract class AuthService {
  User? get currentUser;
  Stream<User?> authStateChanges();

  Future<UserCredential> signInWithGoogle();
  Future<UserCredential> signUpWithEmailPassword({
    required String email,
    required String password,
  });
  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  });
  Future<void> signOut();
  Future<void> deleteCurrentUser();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
    : _auth = auth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  @override
  Future<UserCredential> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw const AuthFlowException(AuthErrorCode.googleCancelled);
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return _auth.signInWithCredential(credential);
  }

  @override
  Future<UserCredential> signUpWithEmailPassword({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Best-effort Google sign-out.
    }
  }

  @override
  Future<void> deleteCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFlowException(AuthErrorCode.userNotFound);
    }
    await user.delete();
  }
}

class NoopAuthService implements AuthService {
  @override
  User? get currentUser => null;

  @override
  Stream<User?> authStateChanges() => const Stream<User?>.empty();

  @override
  Future<UserCredential> signInWithGoogle() async {
    throw const AuthFlowException(AuthErrorCode.firebaseUnavailable);
  }

  @override
  Future<UserCredential> signUpWithEmailPassword({
    required String email,
    required String password,
  }) async {
    throw const AuthFlowException(AuthErrorCode.firebaseUnavailable);
  }

  @override
  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    throw const AuthFlowException(AuthErrorCode.firebaseUnavailable);
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteCurrentUser() async {
    throw const AuthFlowException(AuthErrorCode.firebaseUnavailable);
  }
}

enum AuthErrorCode {
  invalidCredentials,
  invalidEmail,
  userNotFound,
  wrongPassword,
  emailAlreadyInUse,
  weakPassword,
  networkError,
  tooManyRequests,
  googleCancelled,
  requiresRecentLogin,
  firebaseUnavailable,
  unknown,
}

class AuthFlowException implements Exception {
  const AuthFlowException(this.code, {this.message});

  final AuthErrorCode code;
  final String? message;

  @override
  String toString() => message ?? code.name;
}

AuthFlowException mapAuthException(Object error) {
  if (error is AuthFlowException) {
    return error;
  }

  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-credential':
        return const AuthFlowException(AuthErrorCode.invalidCredentials);
      case 'invalid-email':
        return const AuthFlowException(AuthErrorCode.invalidEmail);
      case 'user-not-found':
        return const AuthFlowException(AuthErrorCode.userNotFound);
      case 'wrong-password':
        return const AuthFlowException(AuthErrorCode.wrongPassword);
      case 'email-already-in-use':
        return const AuthFlowException(AuthErrorCode.emailAlreadyInUse);
      case 'weak-password':
        return const AuthFlowException(AuthErrorCode.weakPassword);
      case 'network-request-failed':
        return const AuthFlowException(AuthErrorCode.networkError);
      case 'too-many-requests':
        return const AuthFlowException(AuthErrorCode.tooManyRequests);
      case 'requires-recent-login':
        return const AuthFlowException(AuthErrorCode.requiresRecentLogin);
      default:
        return AuthFlowException(AuthErrorCode.unknown, message: error.message);
    }
  }

  return const AuthFlowException(AuthErrorCode.unknown);
}
