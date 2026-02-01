import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/services/onboarding_service.dart';
import 'package:flutter_application_1/models/user_profile.dart';
import 'package:hive/hive.dart';
import 'dart:io';

void main() {
  group('OnboardingService Integration Tests', () {
    late OnboardingService service;
    // late: Declares variables that will be initialized later in setup.
    // service: Instance of your OnboardingService.
    // box: Hive box storing UserProfile.
    late Box<UserProfile> box;

    setUpAll(() async {
      final tempDir = await Directory.systemTemp.createTemp('hive_test_');
      Hive.init(tempDir.path);
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(UserProfileAdapter());
      }
    });
    // setUpAll: Runs once before all tests.
    // Creates a temporary directory for Hive (isolated test DB).
    // Initializes Hive with that path.
    // Registers the UserProfileAdapter if not already registered (needed for Hive to serialize/deserialize your model).

    setUp(() async {
      // Open box for testing if not already open, otherwise just clear it
      if (Hive.isBoxOpen('test_onboarding')) {
        box = Hive.box<UserProfile>('test_onboarding');
        await box.clear();
      } else {
        box = await Hive.openBox<UserProfile>('test_onboarding');
      }
      service = OnboardingService(profileBox: box);
    });
    // setUp: Runs before each test.
    // Opens the box for testing if not already open, otherwise just clears it.
    // Initializes the OnboardingService with the box.

    tearDown(() async {
      // Just clear the box, don't close it
      await box.clear();
    });
    // tearDown: Runs after each test.
    // Just clears the box, doesn't close it.

    tearDownAll(() async {
      if (Hive.isBoxOpen('test_onboarding')) {
        await box.close();
      }
      await Hive.close();
    });
    // tearDownAll: Runs once after all tests.
    // Closes the box if it's open.
    // Closes Hive.

    group('Initialization', () {
      test('should create new profile if box is empty', () {
        // Assert
        expect(service.profile, isNotNull);
        expect(service.profile.isOnboardingComplete, isFalse);
      });

      test('should load existing profile from box', () async {
        // Arrange
        final existingProfile = UserProfile(
          phoneNumber: '1234567890',
          language: 'en',
          isOnboardingComplete: true,
        );
        await box.put('profile', existingProfile);

        // Act
        final newService = OnboardingService(profileBox: box);

        // Assert
        expect(newService.profile.phoneNumber, equals('1234567890'));
        expect(newService.profile.language, equals('en'));
        expect(newService.profile.isOnboardingComplete, isTrue);
      });
    });

    group('Phone Number', () {
      test('should save phone number and country code', () async {
        // Act
        await service.savePhoneNumber('1234567890', '+1');

        // Assert
        expect(service.phoneNumber, equals('1234567890'));
        expect(service.countryCode, equals('+1'));

        // Verify persistence
        final savedProfile = box.get('profile');
        expect(savedProfile?.phoneNumber, equals('1234567890'));
        expect(savedProfile?.countryCode, equals('+1'));
      });
    });

    group('Language', () {
      test('should save language', () async {
        // Act
        await service.saveLanguage('en');

        // Assert
        expect(service.language, equals('en'));

        // Verify persistence
        final savedProfile = box.get('profile');
        expect(savedProfile?.language, equals('en'));
      });
    });

    group('Due Date and LMD', () {
      test('should save LMD and calculate due date', () async {
        // Arrange
        final lmd = DateTime.utc(2023, 12, 1);

        // Act
        await service.saveLMD(lmd);

        // Assert
        expect(service.lmd, equals(lmd));
        expect(service.dueDate,
            equals(DateTime.utc(2024, 9, 6))); // LMD + 280 days

        // Verify persistence
        final savedProfile = box.get('profile');
        expect(savedProfile?.lmd, equals(lmd));
        expect(savedProfile?.dueDate, equals(DateTime.utc(2024, 9, 6)));
      });
    });

    group('Parity', () {
      test('should save parity', () async {
        // Act
        await service.saveParity('first');

        // Assert
        expect(service.parity, equals('first'));

        // Verify persistence
        final savedProfile = box.get('profile');
        expect(savedProfile?.parity, equals('first'));
      });
    });

    group('Onboarding Completion', () {
      test('should set onboarding complete', () async {
        // Act
        await service.setOnboardingComplete(true);

        // Assert
        expect(service.isOnboardingComplete, isTrue);

        // Verify persistence
        final savedProfile = box.get('profile');
        expect(savedProfile?.isOnboardingComplete, isTrue);
      });
    });

    group('Data Persistence', () {
      test('should persist data across service instances', () async {
        // Arrange
        await service.savePhoneNumber('1234567890', '+1');
        await service.saveLanguage('en');
        await service.setOnboardingComplete(true);

        // Act - Create new service instance with same box
        final newService = OnboardingService(profileBox: box);

        // Assert
        expect(newService.phoneNumber, equals('1234567890'));
        expect(newService.countryCode, equals('+1'));
        expect(newService.language, equals('en'));
        expect(newService.isOnboardingComplete, isTrue);
      });
    });

    group('Gestational Age Calculation', () {
      test('should calculate gestational age correctly', () async {
        // Arrange - Set due date to 20 weeks from now
        final dueDate =
            DateTime.now().toUtc().add(const Duration(days: 140)); // 20 weeks
        await service.saveDueDate(dueDate);

        // Act
        final weeks = service.getGestationalAgeInWeeks();

        // Assert - Should be 20 weeks pregnant (280 - 140 = 140 days = 20 weeks)
        expect(weeks, equals(20));
      });
    });
  });
}
