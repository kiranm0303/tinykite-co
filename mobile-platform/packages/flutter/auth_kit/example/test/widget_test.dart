// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:auth_kit_example/main.dart';
import 'package:auth_kit/auth_kit.dart';

void main() {
  testWidgets('LoginScreen renders and toggles Sign Up mode', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ExampleApp());

    // Verify that the LoginScreen is present
    expect(find.byType(LoginScreen), findsOneWidget);

    // Verify that we have a TinyKiteScaffold (which renders as Scaffold on Android test env)
    // Note: TinyKiteScaffold wraps the platform specific scaffold.
    // Since we are running in test environment which defaults to Android, we expect Scaffold.
    expect(find.byType(Scaffold), findsOneWidget);

    // Verify Sign In mode initially
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    // Toggle to Sign Up
    await tester.tap(find.text("Don't have an account? Sign Up"));
    await tester.pump();

    // Verify Sign Up mode
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
  });

  testWidgets('Apple Sign In is hidden on Android', (WidgetTester tester) async {
    // Simulate Android platform
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    
    await tester.pumpWidget(const ExampleApp());

    // Verify Apple icon is NOT present (using icon data because text might vary)
    expect(find.byIcon(Icons.apple), findsNothing);
    // Verify Google is present
    expect(find.byIcon(Icons.g_mobiledata), findsOneWidget);

    // Reset platform
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Apple Sign In is visible on iOS', (WidgetTester tester) async {
    // Simulate iOS platform
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    
    await tester.pumpWidget(const ExampleApp());

    // Verify Apple icon IS present
    expect(find.byIcon(Icons.apple), findsOneWidget);

    // Reset platform
    debugDefaultTargetPlatformOverride = null;
  });
}
