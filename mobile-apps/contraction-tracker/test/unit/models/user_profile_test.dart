import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/user_profile.dart';

void main() {
  group('UserProfile Model Unit Tests', () {
    test('should create a user profile with default values', () {
      // Act
      final profile = UserProfile();

      // Assert
      expect(profile.phoneNumber, isNull);
      expect(profile.countryCode, isNull);
      expect(profile.language, isNull);
      expect(profile.dueDate, isNull);
      expect(profile.lmd, isNull);
      expect(profile.parity, isNull);
      expect(profile.authToken, isNull);
      expect(profile.isOnboardingComplete, isFalse);
    });

    test('should create a user profile with all fields populated', () {
      // Arrange
      final dueDate = DateTime.utc(2024, 9, 1);
      final lmd = DateTime.utc(2023, 12, 1);

      // Act
      final profile = UserProfile(
        phoneNumber: '1234567890',
        countryCode: '+1',
        language: 'en',
        dueDate: dueDate,
        lmd: lmd,
        parity: 'first',
        authToken: 'test_token',
        isOnboardingComplete: true,
      );

      // Assert
      expect(profile.phoneNumber, equals('1234567890'));
      expect(profile.countryCode, equals('+1'));
      expect(profile.language, equals('en'));
      expect(profile.dueDate, equals(dueDate));
      expect(profile.lmd, equals(lmd));
      expect(profile.parity, equals('first'));
      expect(profile.authToken, equals('test_token'));
      expect(profile.isOnboardingComplete, isTrue);
    });

    group('calculateDueDateFromLMD', () {
      test('should calculate due date correctly from LMD', () {
        // Arrange
        final lmd = DateTime.utc(2023, 12, 1);
        final profile = UserProfile(lmd: lmd);

        // Act
        final calculatedDueDate = profile.calculateDueDateFromLMD();

        // Assert
        final expectedDueDate = DateTime.utc(2024, 9, 6); // 280 days later
        expect(calculatedDueDate, equals(expectedDueDate));
      });

      test('should return null when LMD is not set', () {
        // Arrange
        final profile = UserProfile();

        // Act
        final calculatedDueDate = profile.calculateDueDateFromLMD();

        // Assert
        expect(calculatedDueDate, isNull);
      });

      test('should calculate due date for different LMD dates', () {
        // Test case 1
        final profile1 = UserProfile(lmd: DateTime.utc(2024, 1, 1));
        expect(
          profile1.calculateDueDateFromLMD(),
          equals(DateTime.utc(2024, 10, 7)),
        );

        // Test case 2
        final profile2 = UserProfile(lmd: DateTime.utc(2024, 6, 15));
        expect(
          profile2.calculateDueDateFromLMD(),
          equals(DateTime.utc(2025, 3, 22)),
        );
      });

      test('should handle leap year in due date calculation', () {
        // Arrange - LMD in leap year
        final lmd = DateTime.utc(2024, 2, 29); // Leap day
        final profile = UserProfile(lmd: lmd);

        // Act
        final dueDate = profile.calculateDueDateFromLMD();

        // Assert
        expect(dueDate, equals(DateTime.utc(2024, 12, 5)));
      });
    });

    group('getParityDisplayName', () {
      test('should return "First Child" for first parity', () {
        // Arrange
        final profile = UserProfile(parity: 'first');

        // Act
        final displayName = profile.getParityDisplayName();

        // Assert
        expect(displayName, equals('First Child'));
      });

      test('should return "Second Child" for second parity', () {
        // Arrange
        final profile = UserProfile(parity: 'second');

        // Act
        final displayName = profile.getParityDisplayName();

        // Assert
        expect(displayName, equals('Second Child'));
      });

      test('should return "Third Child" for third parity', () {
        // Arrange
        final profile = UserProfile(parity: 'third');

        // Act
        final displayName = profile.getParityDisplayName();

        // Assert
        expect(displayName, equals('Third Child'));
      });

      test('should return "Fourth or More" for fourth_or_more parity', () {
        // Arrange
        final profile = UserProfile(parity: 'fourth_or_more');

        // Act
        final displayName = profile.getParityDisplayName();

        // Assert
        expect(displayName, equals('Fourth or More'));
      });

      test('should return "Not specified" for null parity', () {
        // Arrange
        final profile = UserProfile();

        // Act
        final displayName = profile.getParityDisplayName();

        // Assert
        expect(displayName, equals('Not specified'));
      });

      test('should return "Not specified" for unknown parity', () {
        // Arrange
        final profile = UserProfile(parity: 'unknown');

        // Act
        final displayName = profile.getParityDisplayName();

        // Assert
        expect(displayName, equals('Not specified'));
      });
    });

    group('getFullPhoneNumber', () {
      test('should return full phone number with country code', () {
        // Arrange
        final profile = UserProfile(
          phoneNumber: '1234567890',
          countryCode: '+1',
        );

        // Act
        final fullNumber = profile.getFullPhoneNumber();

        // Assert
        expect(fullNumber, equals('+1 1234567890'));
      });

      test('should return phone number when country code is null', () {
        // Arrange
        final profile = UserProfile(phoneNumber: '1234567890');

        // Act
        final fullNumber = profile.getFullPhoneNumber();

        // Assert
        expect(fullNumber, equals('1234567890'));
      });

      test('should return "Not provided" when phone number is null', () {
        // Arrange
        final profile = UserProfile();

        // Act
        final fullNumber = profile.getFullPhoneNumber();

        // Assert
        expect(fullNumber, equals('Not provided'));
      });

      test('should handle different country codes', () {
        // Test +91 (India)
        final profile1 = UserProfile(
          phoneNumber: '9876543210',
          countryCode: '+91',
        );
        expect(profile1.getFullPhoneNumber(), equals('+91 9876543210'));

        // Test +44 (UK)
        final profile2 = UserProfile(
          phoneNumber: '7700900123',
          countryCode: '+44',
        );
        expect(profile2.getFullPhoneNumber(), equals('+44 7700900123'));
      });

      test('should handle special characters in phone number', () {
        // Arrange
        final profile = UserProfile(
          phoneNumber: '(123) 456-7890',
          countryCode: '+1',
        );

        // Act
        final fullNumber = profile.getFullPhoneNumber();

        // Assert
        expect(fullNumber, equals('+1 (123) 456-7890'));
      });
    });
  });
}
