import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_application_1/main.dart' as app;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_application_1/models/contraction.dart';
import 'package:flutter_application_1/models/user_profile.dart';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_1/services/providers.dart';
import 'package:flutter_application_1/services/onboarding_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Contraction Tracker E2E Test', () {
    late Box<UserProfile> userProfileBox;

    setUp(() async {
      // Initialize Hive with a temporary directory for testing
      final tempDir = await Directory.systemTemp.createTemp('e2e_test_');
      await Hive.initFlutter(tempDir.path);

      // Register adapters
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(ContractionAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(UserProfileAdapter());
      }

      // Open boxes
      await Hive.openBox<Contraction>('contractionsBox');
      await Hive.openBox('appState');
      userProfileBox = await Hive.openBox<UserProfile>('userProfileBox');

      // Create a profile with onboarding complete to skip onboarding screens
      final profile = UserProfile(
        phoneNumber: '1234567890',
        countryCode: '+1',
        language: 'en',
        parity: 'first',
        isOnboardingComplete: true,
      );
      await userProfileBox.put('profile', profile);
    });

    tearDown(() async {
      // Clean up Hive
      await Hive.close();
    });

    testWidgets('Start timer, stop timer, verify history row appears',
        (WidgetTester tester) async {
      // Launch the app
      // Launch the app manually to inject the test Hive boxes
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            onboardingServiceProvider.overrideWith(
              (ref) => OnboardingService(profileBox: userProfileBox),
            ),
          ],
          child: const app.MyApp(),
        ),
      );

      // Wait for the app to settle
      await tester.pumpAndSettle();

      // Verify we're on the Contraction Tracker screen (not onboarding)
      expect(find.text('Contraction Tracker'), findsOneWidget);

      // Verify the START button is visible
      expect(find.text('START'), findsOneWidget);

      // Verify history is empty initially
      expect(find.text('No contractions recorded yet'), findsOneWidget);

      // Tap the START button
      await tester.tap(find.text('START'));
      await tester.pumpAndSettle();

      // Verify the button changed to STOP
      expect(find.text('STOP'), findsOneWidget);
      expect(find.text('START'), findsNothing);

      // Wait for 3 seconds to let the timer run
      // Simulate 20 seconds passing, pumping each second to allow UI updates
      for (int i = 0; i < 20; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      // Tap the STOP button
      await tester.tap(find.text('STOP'));
      await tester.pumpAndSettle();

      // Verify the button changed back to START
      expect(find.text('START'), findsOneWidget);
      expect(find.text('STOP'), findsNothing);

      // Verify that "No contractions recorded yet" is gone
      expect(find.text('No contractions recorded yet'), findsNothing);

      // Verify a history row appeared (Dismissible widgets are used for rows)
      expect(find.byType(Dismissible), findsOneWidget);

      // Verify the duration shows 20 seconds (any Text containing the number 20)
      expect(find.textContaining('20'), findsWidgets);
    });
  });
}
