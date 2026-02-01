// import 'package:flutter/material.dart';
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
import 'package:flutter_application_1/services/contraction_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Contraction Tracker 5-1-1 Rule Test', () {
    late Box<UserProfile> userProfileBox;
    late Box<Contraction> contractionBox;
    late Box appStateBox;

    setUp(() async {
      // Initialize Hive with a temporary directory for testing
      final tempDir = await Directory.systemTemp.createTemp('e2e_test_511_');
      await Hive.initFlutter(tempDir.path);

      // Register adapters
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(ContractionAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(UserProfileAdapter());
      }

      // Open boxes
      contractionBox = await Hive.openBox<Contraction>('contractionsBox');
      appStateBox = await Hive.openBox('appState');
      userProfileBox = await Hive.openBox<UserProfile>('userProfileBox');

      // Create a profile with onboarding complete (full term for alert)
      final profile = UserProfile(
        phoneNumber: '1234567890',
        countryCode: '+1',
        language: 'en',
        parity: 'first',
        isOnboardingComplete: true,
        dueDate:
            DateTime.now().toUtc().add(const Duration(days: 7)), // Full term
      );
      await userProfileBox.put('profile', profile);
    });

    tearDown(() async {
      await Hive.close();
    });

    testWidgets('Verify 5-1-1 rule popup appears with reduced thresholds',
        (WidgetTester tester) async {
      // Create a service with reduced thresholds for testing
      final testService = ContractionService(
        contractionBox: contractionBox,
        stateBox: appStateBox,
      );

      // Configure thresholds:
      // - Min duration: 10 seconds
      // - Min interval: 10 seconds
      // - Max interval: 120 seconds (2 mins)
      // - Min pattern span: 1 minute
      // - Min contractions: 3
      testService.ruleMinDuration = const Duration(seconds: 10);
      testService.ruleMinInterval = const Duration(seconds: 10);
      testService.ruleMaxInterval = const Duration(seconds: 120);
      testService.ruleMinPatternSpan = const Duration(minutes: 1);
      testService.ruleMinContractions = 3;

      // Pre-populate contractions to meet the criteria
      // We need at least 3 contractions spanning at least 1 minute
      // Pattern:
      // 1. Start: T-90s, Duration: 15s (Interval to next: 30s)
      // 2. Start: T-45s, Duration: 15s (Interval to next: 30s)
      // 3. Start: T-0s, Duration: 15s (Current one we will "finish" in the test)

      final now = DateTime.now().toUtc();

      // Add first two contractions directly to the box
      final c1 = Contraction(
        startTime: now.subtract(const Duration(seconds: 90)),
        stopTime: now.subtract(const Duration(seconds: 75)),
      ); // Duration 15s

      final c2 = Contraction(
        startTime: now.subtract(const Duration(seconds: 45)),
        stopTime: now.subtract(const Duration(seconds: 30)),
      ); // Duration 15s, Interval from c1 start = 45s

      await contractionBox.add(c1);
      await contractionBox.add(c2);

      // Launch the app with the configured service
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            contractionServiceProvider.overrideWith((ref) => testService),
            onboardingServiceProvider.overrideWith(
              (ref) => OnboardingService(profileBox: userProfileBox),
            ),
          ],
          child: const app.MyApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify we are on the tracker screen
      expect(find.text('Contraction Tracker'), findsOneWidget);

      // Start the third contraction
      await tester.tap(find.text('START'));
      await tester.pumpAndSettle();

      // Wait for 11 seconds (to exceed min duration of 10s)
      // Pump frames to simulate time passing
      for (int i = 0; i < 11; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      // Stop the contraction
      // This should trigger the check511Rule logic
      await tester.tap(find.text('STOP'));
      await tester.pumpAndSettle();

      // Verify the "5-1-1 Rule Met" dialog appears
      // The text might be "5-1-1 Rule Met. You may be in active labor." or similar
      expect(find.textContaining('5-1-1 Rule Met'), findsOneWidget);

      // Verify "Hospital Alert" title (since we set full term)
      expect(find.text('Hospital Alert'), findsOneWidget);

      // Wait for 3 seconds to let the user see the dialog in the video
      await tester.pump(const Duration(seconds: 3));

      // Dismiss the dialog
      await tester.tap(find.text('I Understand'));
      await tester.pumpAndSettle();

      // Verify dialog is gone
      expect(find.text('Hospital Alert'), findsNothing);
    });
  });
}
