import 'dart:async';
import 'package:flutter/material.dart';
import 'package:auth_kit/auth_kit.dart';
import 'package:design_system/design_system.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    // We use TinyKiteThemeProvider to handle automatic dark mode switching
    return TinyKiteThemeProvider(
      // Example of overriding the primary color
      colorsOverride: TinyKiteColors.light().copyWith(
        primary: Colors.orange,
      ),
      child: const ExampleAppContent(),
    );
  }
}

class ExampleAppContent extends StatelessWidget {
  const ExampleAppContent({super.key});

  @override
  Widget build(BuildContext context) {
    // Access the theme to pass to MaterialApp
    final theme = TinyKiteTheme.of(context);

    return MaterialApp(
      title: 'Auth Kit Example',
      theme: theme.themeData,
      home: LoginScreen(
        authProvider: MockAuthProvider(),
        config: const AuthConfig(
          enablePhoneAuth: true,
          socialProviders: [
            SocialProvider.google,
            SocialProvider.apple,
            SocialProvider.facebook,
          ],
        ),
        onLoginSuccess: (user) {
          debugPrint('Login Success: ${user.id}');
        },
      ),
    );
  }
}

// Simple mock provider for demonstration
class MockAuthProvider implements AuthProvider {
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  Stream<AuthUser?> get authStateChanges => _controller.stream;

  @override
  Future<AuthUser?> signInWithEmailAndPassword(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (password == 'password') {
      return MockUser(id: '123', email: email);
    }
    throw Exception('Invalid password (use "password")');
  }

  @override
  Future<AuthUser?> signUpWithEmailAndPassword(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    return MockUser(id: 'new_user_123', email: email);
  }

  @override
  Future<AuthUser?> signInWithPhone(String phoneNumber, String smsCode) async {
    await Future.delayed(const Duration(seconds: 1));
    return MockUser(id: '456', phoneNumber: phoneNumber);
  }

  @override
  Future<AuthUser?> signInWithSocial(String provider) async {
    await Future.delayed(const Duration(seconds: 1));
    return MockUser(id: '789', displayName: 'Social User');
  }

  @override
  Future<void> signOut() async {
    // no-op
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    // no-op
  }

  @override
  Future<void> verifyPhoneNumber(String phoneNumber, {required Function(String verificationId) onCodeSent, required Function(Exception e) onVerificationFailed}) async {
    await Future.delayed(const Duration(seconds: 1));
    if (phoneNumber.isNotEmpty) {
      onCodeSent('mock_verification_id');
    } else {
      onVerificationFailed(Exception('Invalid phone number'));
    }
  }
}

class MockUser implements AuthUser {
  @override
  final String id;
  @override
  final String? email;
  @override
  final String? phoneNumber;
  @override
  final String? displayName;
  @override
  final String? photoUrl;

  MockUser({
    required this.id,
    this.email,
    this.phoneNumber,
    this.displayName,
    this.photoUrl,
  });
}
