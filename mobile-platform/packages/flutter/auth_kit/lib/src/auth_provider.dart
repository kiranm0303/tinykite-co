import 'dart:async';

abstract class AuthUser {
  String get id;
  String? get email;
  String? get phoneNumber;
  String? get displayName;
  String? get photoUrl;
}

abstract class AuthProvider {
  Stream<AuthUser?> get authStateChanges;
  
  Future<AuthUser?> signInWithEmailAndPassword(String email, String password);
  Future<AuthUser?> signUpWithEmailAndPassword(String email, String password);
  Future<AuthUser?> signInWithPhone(String phoneNumber, String smsCode);
  Future<AuthUser?> signInWithSocial(String provider);
  Future<void> signOut();
  
  Future<void> sendPasswordResetEmail(String email);
  Future<void> verifyPhoneNumber(String phoneNumber, {
    required Function(String verificationId) onCodeSent,
    required Function(Exception e) onVerificationFailed,
  });
}
