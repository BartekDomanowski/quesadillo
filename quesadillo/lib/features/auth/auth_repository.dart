import 'package:firebase_auth/firebase_auth.dart';

enum SignInResult() {
  success,
  invalidEmail,
  userDisabled,
  invalidCredentials,
  networkError,
}

enum SignUpResult() {
  success,
  invalidEmail,
  emailAlreadyInUse,
  weakPassword,
  networkError,
}

class AuthRepository({required final FirebaseAuth firebaseAuth}) {
  Stream<bool> get isSignedInStream =>
      firebaseAuth.authStateChanges().map((user) => user != null);

  bool get isSignedIn => firebaseAuth.currentUser != null;

  String get userId => firebaseAuth.currentUser!.uid;

  String get userEmail => firebaseAuth.currentUser!.email!;

  Future<SignInResult> signIn(String email, String password) async {
    try {
      await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return SignInResult.success;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          return SignInResult.invalidEmail;
        case 'user-disabled':
          return SignInResult.userDisabled;
        case 'invalid-credential' || 'user-not-found' || 'wrong-password':
          return SignInResult.invalidCredentials;
        case 'network-request-failed':
          return SignInResult.networkError;
        default:
          rethrow;
      }
    }
  }

  Future<SignUpResult> signUp(String email, String password) async {
    try {
      await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return SignUpResult.success;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          return SignUpResult.invalidEmail;
        case 'email-already-in-use':
          return SignUpResult.emailAlreadyInUse;
        case 'weak-password':
          return SignUpResult.weakPassword;
        case 'network-request-failed':
          return SignUpResult.networkError;
        default:
          rethrow;
      }
    }
  }

  Future<void> sendPasswordReset(String email) =>
      firebaseAuth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => firebaseAuth.signOut();
}
