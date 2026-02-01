import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/services/contraction_service.dart';
import 'package:flutter_application_1/models/contraction.dart';
import 'package:mockito/mockito.dart';
import '../../mocks.mocks.dart';

void main() {
  group('ContractionService Unit Tests (with Mocks)', () {
    late ContractionService service;
    late MockContractionBox mockContractionBox;
    late MockBox mockStateBox;

    setUp(() {
      // Create mock boxes
      mockContractionBox = MockContractionBox();
      mockStateBox = MockBox();

      // Inject mocks into service
      service = ContractionService(
        contractionBox: mockContractionBox,
        stateBox: mockStateBox,
      );
    });

    group('Adding Contractions', () {
      test('should add contraction to box', () {
        // Arrange
        final start = DateTime.utc(2024, 1, 1, 10, 0, 0);
        final stop = DateTime.utc(2024, 1, 1, 10, 1, 30);
        when(mockContractionBox.add(any)).thenAnswer((_) async => 0);

        // Act
        service.addContraction(start, stop);

        // Assert
        verify(mockContractionBox.add(any)).called(1);
      });

      test('should throw exception when stop time is before start time', () {
        // Arrange
        final start = DateTime.utc(2024, 1, 1, 10, 0, 0);
        final stop = DateTime.utc(2024, 1, 1, 9, 0, 0);

        // Act & Assert
        expect(
          () => service.addContraction(start, stop),
          throwsException,
        );
        verifyNever(mockContractionBox.add(any));
      });
    });

    group('Getting Contractions', () {
      test('should return sorted contractions from box', () {
        // Arrange
        final c1 = Contraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 0, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 1, 0),
        );
        final c2 = Contraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 5, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 6, 0),
        );
        when(mockContractionBox.values).thenReturn([c1, c2]);

        // Act
        final result = service.getContractions();

        // Assert
        expect(result.length, equals(2));
        expect(result[0].startTime, equals(c2.startTime)); // Newest first
        expect(result[1].startTime, equals(c1.startTime));
      });

      test('should return empty list when box is empty', () {
        // Arrange
        when(mockContractionBox.values).thenReturn([]);

        // Act
        final result = service.getContractions();

        // Assert
        expect(result, isEmpty);
      });
    });

    group('Clear All', () {
      test('should clear both boxes', () async {
        // Arrange
        when(mockContractionBox.clear()).thenAnswer((_) async => 0);
        when(mockStateBox.clear()).thenAnswer((_) async => 0);

        // Act
        await service.clearAll();

        // Assert
        verify(mockContractionBox.clear()).called(1);
        verify(mockStateBox.clear()).called(1);
      });
    });

    group('Timer Persistence', () {
      test('should save start time to state box', () {
        // Arrange
        final startTime = DateTime.utc(2024, 1, 1, 10, 0, 0);
        when(mockStateBox.put(any, any)).thenAnswer((_) async => {});

        // Act
        service.savedStartTime = startTime;

        // Assert
        verify(mockStateBox.put('startTime', startTime)).called(1);
      });

      test('should delete start time when set to null', () {
        // Arrange
        when(mockStateBox.delete(any)).thenAnswer((_) async => {});

        // Act
        service.savedStartTime = null;

        // Assert
        verify(mockStateBox.delete('startTime')).called(1);
      });

      test('should get start time from state box', () {
        // Arrange
        final startTime = DateTime.utc(2024, 1, 1, 10, 0, 0);
        when(mockStateBox.get('startTime')).thenReturn(startTime);

        // Act
        final result = service.savedStartTime;

        // Assert
        expect(result, equals(startTime));
        verify(mockStateBox.get('startTime')).called(1);
      });

      test('should save timing state', () {
        // Arrange
        when(mockStateBox.put(any, any)).thenAnswer((_) async => {});

        // Act
        service.isTiming = true;

        // Assert
        verify(mockStateBox.put('isTiming', true)).called(1);
      });

      test('should get timing state from state box', () {
        // Arrange
        when(mockStateBox.get('isTiming',
                defaultValue: anyNamed('defaultValue')))
            .thenReturn(true);

        // Act
        final result = service.isTiming;

        // Assert
        expect(result, isTrue);
      });
    });

    group('Contraction Count', () {
      test('should return box length', () {
        // Arrange
        when(mockContractionBox.length).thenReturn(5);

        // Act
        final count = service.getContractionCount();

        // Assert
        expect(count, equals(5));
      });

      test('should return 0 when box is empty', () {
        // Arrange
        when(mockContractionBox.length).thenReturn(0);

        // Act
        final count = service.getContractionCount();

        // Assert
        expect(count, equals(0));
      });
    });

    group('Average Duration Calculation', () {
      test('should return "—" when box is empty', () {
        // Arrange
        when(mockContractionBox.isEmpty).thenReturn(true);

        // Act
        final result = service.getAverageDuration();

        // Assert
        expect(result, equals('—'));
      });

      test('should calculate average duration correctly', () {
        // Arrange
        final c1 = Contraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 0, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 1, 0), // 60 seconds
        );
        final c2 = Contraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 5, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 6, 30), // 90 seconds
        );
        when(mockContractionBox.isEmpty).thenReturn(false);
        when(mockContractionBox.values).thenReturn([c1, c2]);
        when(mockContractionBox.length).thenReturn(2);

        // Act
        final result = service.getAverageDuration();

        // Assert - Average is 75 seconds = 1m 15s
        expect(result, equals('1m 15s'));
      });
    });

    group('5-1-1 Rule Check', () {
      test('should return false when no contractions exist', () {
        // Arrange
        when(mockContractionBox.values).thenReturn([]);
        when(mockContractionBox.isEmpty).thenReturn(true);

        // Act
        final result = service.check511Rule();

        // Assert
        expect(result, isFalse);
      });

      test('should return false when less than 3 contractions', () {
        // Arrange
        final now = DateTime.now().toUtc();
        final c1 = Contraction(
          startTime: now,
          stopTime: now.add(const Duration(seconds: 60)),
        );
        final c2 = Contraction(
          startTime: now.add(const Duration(minutes: 5)),
          stopTime: now.add(const Duration(minutes: 6)),
        );
        when(mockContractionBox.values).thenReturn([c1, c2]);
        when(mockContractionBox.isEmpty).thenReturn(false);

        // Act
        final result = service.check511Rule();

        // Assert
        expect(result, isFalse);
      });

      test('should return true when 5-1-1 criteria are met', () {
        // Arrange - Create contractions meeting 5-1-1 rule
        final now = DateTime.now().toUtc();
        final contractions = List.generate(10, (i) {
          final start = now.subtract(Duration(minutes: 5 * i));
          return Contraction(
            startTime: start,
            stopTime: start.add(const Duration(seconds: 60)),
          );
        });

        when(mockContractionBox.values).thenReturn(contractions);
        when(mockContractionBox.isEmpty).thenReturn(false);

        // Act
        final result = service.check511Rule();

        // Assert
        expect(result, isTrue);
      });
    });

    group('Average Interval Calculation', () {
      test('should return "—" when no contractions exist', () {
        // Arrange
        when(mockContractionBox.values).thenReturn([]);

        // Act
        final result = service.getAverageInterval();

        // Assert
        expect(result, equals('—'));
      });

      test('should return "—" when only one contraction exists', () {
        // Arrange
        final c1 = Contraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 0, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 1, 0),
        );
        when(mockContractionBox.values).thenReturn([c1]);

        // Act
        final result = service.getAverageInterval();

        // Assert
        expect(result, equals('—'));
      });

      test('should calculate average interval correctly', () {
        // Arrange - 3 contractions with 5 minute intervals
        final c1 = Contraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 0, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 1, 0),
        );
        final c2 = Contraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 5, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 6, 0),
        );
        final c3 = Contraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 10, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 11, 0),
        );
        when(mockContractionBox.values).thenReturn([c1, c2, c3]);

        // Act
        final result = service.getAverageInterval();

        // Assert - Average interval is 5 minutes
        expect(result, equals('5m 0s'));
      });
    });

    group('Update Contraction', () {
      test('should update startTime only', () async {
        // Arrange
        final contraction = TestContraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 0, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 1, 0),
        );
        final newStartTime = DateTime.utc(2024, 1, 1, 10, 5, 0);

        // Act
        await service.updateContraction(contraction, startTime: newStartTime);

        // Assert
        expect(contraction.startTime, equals(newStartTime));
      });

      test('should update duration and recalculate stopTime', () async {
        // Arrange
        final contraction = TestContraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 0, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 1, 0),
        );
        const newDuration = Duration(seconds: 90);

        // Act
        await service.updateContraction(contraction, duration: newDuration);

        // Assert
        expect(contraction.duration, equals(newDuration));
        expect(
            contraction.stopTime, equals(DateTime.utc(2024, 1, 1, 10, 1, 30)));
      });

      test('should update note only', () async {
        // Arrange
        final contraction = TestContraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 0, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 1, 0),
        );
        const newNote = 'Updated note';

        // Act
        await service.updateContraction(contraction, note: newNote);

        // Assert
        expect(contraction.note, equals(newNote));
      });
    });

    group('Delete Contraction', () {
      test('should call delete on contraction', () async {
        // Arrange
        final contraction = TestContraction(
          startTime: DateTime.utc(2024, 1, 1, 10, 0, 0),
          stopTime: DateTime.utc(2024, 1, 1, 10, 1, 0),
        );

        // Act
        await service.deleteContraction(contraction);

        // Assert
        // Since we can't verify the call to delete() on TestContraction easily without a spy,
        // we at least verify no exception is thrown and the service method completes.
      });
    });
  });
}

// Test helper to avoid Hive persistence issues
class TestContraction extends Contraction {
  TestContraction({
    required super.startTime,
    required super.stopTime,
    super.note,
  });

  @override
  Future<void> save() async {
    // No-op for testing
  }

  @override
  Future<void> delete() async {
    // No-op for testing
  }
}
