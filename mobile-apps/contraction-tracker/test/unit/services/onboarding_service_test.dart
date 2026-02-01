import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/services/onboarding_service.dart';
import 'package:flutter_application_1/models/user_profile.dart';
import 'package:mockito/mockito.dart';
import '../../mocks.mocks.dart';

void main() {
  group('OnboardingService Unit Tests (with Mocks)', () {
    late OnboardingService service;
    late MockUserProfileBox mockBox;

    setUp(() {
      // Create mock box
      mockBox = MockUserProfileBox();

      // Setup default behavior for empty box
      when(mockBox.isEmpty).thenReturn(true);
      when(mockBox.put(any, any)).thenAnswer((_) async => {});

      // Inject mock into service
      service = OnboardingService(profileBox: mockBox);
    });

    group('Initialization', () {
      test('should create new profile when box is empty', () {
        // Assert
        expect(service.profile, isNotNull);
        expect(service.profile.isOnboardingComplete, isFalse);
        verify(mockBox.put('profile', any)).called(1);
      });

      test('should load existing profile from box', () {
        // Arrange
        final existingProfile = UserProfile(
          phoneNumber: '1234567890',
          language: 'en',
          isOnboardingComplete: true,
        );
        when(mockBox.isEmpty).thenReturn(false);
        when(mockBox.get('profile')).thenReturn(existingProfile);

        // Act
        final newService = OnboardingService(profileBox: mockBox);

        // Assert
        expect(newService.profile.phoneNumber, equals('1234567890'));
        expect(newService.profile.language, equals('en'));
        expect(newService.profile.isOnboardingComplete, isTrue);
      });
    });

    group('Onboarding Completion', () {
      test('should return false when onboarding is not complete', () {
        // Assert
        expect(service.isOnboardingComplete, isFalse);
      });
    });

    group('Phone Number', () {
      test('should return null when phone number is not set', () {
        // Assert
        expect(service.phoneNumber, isNull);
        expect(service.countryCode, isNull);
      });
    });

    group('Language', () {
      test('should return null when language is not set', () {
        // Assert
        expect(service.language, isNull);
      });
    });

    group('Due Date', () {
      test('should return null when due date is not set', () {
        // Assert
        expect(service.dueDate, isNull);
      });
    });

    group('LMD (Last Menstrual Date)', () {
      test('should return null when LMD is not set', () {
        // Assert
        expect(service.lmd, isNull);
      });
    });

    group('Update Methods', () {
      late TestUserProfile testProfile;

      setUp(() {
        testProfile = TestUserProfile();
        when(mockBox.isEmpty).thenReturn(false);
        when(mockBox.get('profile')).thenReturn(testProfile);
        // Re-initialize service to load the test profile
        service = OnboardingService(profileBox: mockBox);
      });

      test('should update due date and clear LMD', () async {
        // Arrange
        final newDueDate = DateTime.utc(2024, 12, 25);

        // Act
        await service.updateDueDate(newDueDate);

        // Assert
        expect(service.dueDate, equals(newDueDate));
        expect(service.lmd, isNull);
      });

      test('should update LMD and calculate due date', () async {
        // Arrange
        final newLMD = DateTime.utc(2024, 1, 1);

        // Act
        await service.updateLMD(newLMD);

        // Assert
        expect(service.lmd, equals(newLMD));
        expect(service.dueDate, equals(DateTime.utc(2024, 10, 7)));
      });

      test('should update parity', () async {
        // Arrange
        const newParity = 'G2P1';

        // Act
        await service.updateParity(newParity);

        // Assert
        expect(service.parity, equals(newParity));
      });
    });

    group('Calculate Due Date from LMD', () {
      test('should calculate due date correctly', () {
        // Arrange
        final lmd = DateTime.utc(2023, 12, 1);

        // Act
        final dueDate = service.calculateDueDateFromLMD(lmd);

        // Assert
        expect(dueDate, equals(DateTime.utc(2024, 9, 6))); // 280 days later
      });

      test('should calculate due date for different dates', () {
        // Test case 1
        expect(
          service.calculateDueDateFromLMD(DateTime.utc(2024, 1, 1)),
          equals(DateTime.utc(2024, 10, 7)),
        );

        // Test case 2
        expect(
          service.calculateDueDateFromLMD(DateTime.utc(2024, 6, 15)),
          equals(DateTime.utc(2025, 3, 22)),
        );
      });
    });

    group('Parity', () {
      test('should return null when parity is not set', () {
        // Assert
        expect(service.parity, isNull);
      });
    });

    group('Auth Token', () {
      test('should return null when auth token is not set', () {
        // Assert
        expect(service.authToken, isNull);
      });
    });

    group('Gestational Age Calculation', () {
      test('should return 0 when due date is not set', () {
        // Act
        final weeks = service.getGestationalAgeInWeeks();

        // Assert
        expect(weeks, equals(0));
      });

      test('should calculate weeks correctly based on due date', () {
        // Arrange - Manually set due date on profile without calling save
        final profile = service.profile;
        // Set due date 20 weeks in the future (140 days)
        profile.dueDate = DateTime.now().toUtc().add(const Duration(days: 140));

        // Act
        final weeks = service.getGestationalAgeInWeeks();

        // Assert - Should be 20 weeks pregnant (280 - 140 = 140 days = 20 weeks)
        expect(weeks, equals(20));
      });
    });

    group('Calculate Due Date from LMD', () {
      test('should add 280 days to LMD', () {
        // Arrange
        final lmd = DateTime.utc(2024, 1, 1);

        // Act
        final dueDate = service.calculateDueDateFromLMD(lmd);

        // Assert
        expect(dueDate, equals(DateTime.utc(2024, 10, 7)));
      });
    });
  });
}

// Test helper to avoid Hive persistence issues
class TestUserProfile extends UserProfile {
  TestUserProfile({
    super.phoneNumber,
    super.countryCode,
    super.language,
    super.dueDate,
    super.lmd,
    super.parity,
    super.authToken,
    super.isOnboardingComplete = false,
  });

  @override
  Future<void> save() async {
    // No-op for testing
  }
}
