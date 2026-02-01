import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/contraction.dart';

void main() {
  group('Contraction Model Unit Tests', () {
    test('should create a contraction with valid start and stop times', () {
      // Arrange
      final startTime = DateTime.utc(2024, 1, 1, 10, 0, 0);
      final stopTime = DateTime.utc(2024, 1, 1, 10, 1, 30);

      // Act
      final contraction = Contraction(
        startTime: startTime,
        stopTime: stopTime,
      );

      // Assert
      expect(contraction.startTime, equals(startTime));
      expect(contraction.stopTime, equals(stopTime));
      expect(contraction.note, equals(''));
    });

    test('should create a contraction with a note', () {
      // Arrange
      final startTime = DateTime.utc(2024, 1, 1, 10, 0, 0);
      final stopTime = DateTime.utc(2024, 1, 1, 10, 1, 30);
      const note = 'Strong contraction';

      // Act
      final contraction = Contraction(
        startTime: startTime,
        stopTime: stopTime,
        note: note,
      );

      // Assert
      expect(contraction.note, equals(note));
      expect(contraction.noteController.text, equals(note));
    });

    test('should calculate duration correctly', () {
      // Arrange
      final startTime = DateTime.utc(2024, 1, 1, 10, 0, 0);
      final stopTime = DateTime.utc(2024, 1, 1, 10, 1, 30); // 90 seconds

      // Act
      final contraction = Contraction(
        startTime: startTime,
        stopTime: stopTime,
      );

      // Assert
      expect(contraction.duration.inSeconds, equals(90));
    });

    test('should calculate duration for different time spans', () {
      // Test 1: 45 seconds
      final c1 = Contraction(
        startTime: DateTime.utc(2024, 1, 1, 10, 0, 0),
        stopTime: DateTime.utc(2024, 1, 1, 10, 0, 45),
      );
      expect(c1.duration.inSeconds, equals(45));

      // Test 2: 2 minutes
      final c2 = Contraction(
        startTime: DateTime.utc(2024, 1, 1, 10, 0, 0),
        stopTime: DateTime.utc(2024, 1, 1, 10, 2, 0),
      );
      expect(c2.duration.inSeconds, equals(120));

      // Test 3: 1 hour
      final c3 = Contraction(
        startTime: DateTime.utc(2024, 1, 1, 10, 0, 0),
        stopTime: DateTime.utc(2024, 1, 1, 11, 0, 0),
      );
      expect(c3.duration.inHours, equals(1));
    });

    test('should initialize noteController with note text', () {
      // Arrange & Act
      const note = 'Test note';
      final contraction = Contraction(
        startTime: DateTime.now().toUtc(),
        stopTime: DateTime.now().toUtc().add(const Duration(seconds: 60)),
        note: note,
      );

      // Assert
      expect(contraction.noteController.text, equals(note));
    });

    test('should have isEditing flag set to false by default', () {
      // Arrange & Act
      final contraction = Contraction(
        startTime: DateTime.now().toUtc(),
        stopTime: DateTime.now().toUtc().add(const Duration(seconds: 60)),
      );

      // Assert
      expect(contraction.isEditing, isFalse);
    });

    test('should handle zero duration contractions', () {
      // Arrange & Act
      final now = DateTime.now().toUtc();
      final contraction = Contraction(
        startTime: now,
        stopTime: now,
      );

      // Assert
      expect(contraction.duration.inSeconds, equals(0));
    });

    test('should handle contractions spanning midnight', () {
      // Arrange
      final startTime = DateTime.utc(2024, 1, 1, 23, 59, 0);
      final stopTime = DateTime.utc(2024, 1, 2, 0, 1, 0); // 2 minutes later

      // Act
      final contraction = Contraction(
        startTime: startTime,
        stopTime: stopTime,
      );

      // Assert
      expect(contraction.duration.inMinutes, equals(2));
    });

    test('should have focusNode initialized', () {
      // Arrange & Act
      final contraction = Contraction(
        startTime: DateTime.now().toUtc(),
        stopTime: DateTime.now().toUtc().add(const Duration(seconds: 60)),
      );

      // Assert
      expect(contraction.focusNode, isNotNull);
      expect(contraction.focusNode.hasFocus, isFalse);
    });
  });
}
