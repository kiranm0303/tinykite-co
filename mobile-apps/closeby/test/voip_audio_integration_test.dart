import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:closeby/core/platform/closeby_platform.dart';

/// Integration tests for VoIP audio features
/// Tests the Flutter-to-Native bridge for:
/// - Speakerphone toggle
/// - Speakerphone state query
/// - Proper method channel communication
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel methodChannel = MethodChannel('closeby/core');
  final List<MethodCall> methodCallLog = [];

  setUp(() {
    methodCallLog.clear();

    // Mock method channel handler
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(methodChannel, (MethodCall methodCall) async {
      methodCallLog.add(methodCall);

      // Handle different method calls
      switch (methodCall.method) {
        case 'setSpeakerphone':
          return null;
        case 'isSpeakerphoneOn':
          final args = methodCall.arguments as Map<dynamic, dynamic>?;
          // Return mock value based on test scenario
          return true;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(methodChannel, null);
  });

  group('Speakerphone Control', () {
    test('setSpeakerphone(true) calls native method with correct arguments',
        () async {
      // When enabling speakerphone
      await ClosebyPlatform.instance.setSpeakerphone(true);

      // Then the correct method should be called
      expect(methodCallLog.length, 1);
      expect(methodCallLog[0].method, 'setSpeakerphone');
      expect(methodCallLog[0].arguments, {'enabled': true});
    });

    test('setSpeakerphone(false) calls native method with correct arguments',
        () async {
      // When disabling speakerphone
      await ClosebyPlatform.instance.setSpeakerphone(false);

      // Then the correct method should be called
      expect(methodCallLog.length, 1);
      expect(methodCallLog[0].method, 'setSpeakerphone');
      expect(methodCallLog[0].arguments, {'enabled': false});
    });

    test('isSpeakerphoneOn() calls native method and returns boolean',
        () async {
      // When checking speakerphone state
      final isOn = await ClosebyPlatform.instance.isSpeakerphoneOn();

      // Then the correct method should be called
      expect(methodCallLog.length, 1);
      expect(methodCallLog[0].method, 'isSpeakerphoneOn');

      // And should return a boolean
      expect(isOn, isA<bool>());
    });

    test('isSpeakerphoneOn() returns false when result is null', () async {
      // Given the native method returns null
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel,
              (MethodCall methodCall) async {
        methodCallLog.add(methodCall);
        if (methodCall.method == 'isSpeakerphoneOn') {
          return null; // Simulate null return
        }
        return null;
      });

      // When checking speakerphone state
      final isOn = await ClosebyPlatform.instance.isSpeakerphoneOn();

      // Then it should return false as default
      expect(isOn, false);
    });

    test('isSpeakerphoneOn() returns true when native returns true', () async {
      // Given the native method returns true
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel,
              (MethodCall methodCall) async {
        methodCallLog.add(methodCall);
        if (methodCall.method == 'isSpeakerphoneOn') {
          return true;
        }
        return null;
      });

      // When checking speakerphone state
      final isOn = await ClosebyPlatform.instance.isSpeakerphoneOn();

      // Then it should return true
      expect(isOn, true);
    });

    test('isSpeakerphoneOn() returns false when native returns false',
        () async {
      // Given the native method returns false
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel,
              (MethodCall methodCall) async {
        methodCallLog.add(methodCall);
        if (methodCall.method == 'isSpeakerphoneOn') {
          return false;
        }
        return null;
      });

      // When checking speakerphone state
      final isOn = await ClosebyPlatform.instance.isSpeakerphoneOn();

      // Then it should return false
      expect(isOn, false);
    });
  });

  group('Error Handling', () {
    test('setSpeakerphone handles PlatformException gracefully', () async {
      // Given the native method throws an exception
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel,
              (MethodCall methodCall) async {
        methodCallLog.add(methodCall);
        throw PlatformException(
          code: 'ERROR',
          message: 'Test error',
        );
      });

      // When calling setSpeakerphone
      // Then it should throw the exception
      expect(
        () => ClosebyPlatform.instance.setSpeakerphone(true),
        throwsA(isA<PlatformException>()),
      );
    });

    test('isSpeakerphoneOn handles PlatformException gracefully', () async {
      // Given the native method throws an exception
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel,
              (MethodCall methodCall) async {
        methodCallLog.add(methodCall);
        throw PlatformException(
          code: 'ERROR',
          message: 'Test error',
        );
      });

      // When calling isSpeakerphoneOn
      // Then it should throw the exception
      expect(
        () => ClosebyPlatform.instance.isSpeakerphoneOn(),
        throwsA(isA<PlatformException>()),
      );
    });
  });

  group('Multiple Calls', () {
    test('setSpeakerphone can be toggled multiple times', () async {
      // When toggling speakerphone multiple times
      await ClosebyPlatform.instance.setSpeakerphone(true);
      await ClosebyPlatform.instance.setSpeakerphone(false);
      await ClosebyPlatform.instance.setSpeakerphone(true);
      await ClosebyPlatform.instance.setSpeakerphone(false);

      // Then all calls should be made
      expect(methodCallLog.length, 4);
      expect(methodCallLog[0].arguments, {'enabled': true});
      expect(methodCallLog[1].arguments, {'enabled': false});
      expect(methodCallLog[2].arguments, {'enabled': true});
      expect(methodCallLog[3].arguments, {'enabled': false});
    });

    test('isSpeakerphoneOn can be called multiple times', () async {
      // When checking state multiple times
      await ClosebyPlatform.instance.isSpeakerphoneOn();
      await ClosebyPlatform.instance.isSpeakerphoneOn();
      await ClosebyPlatform.instance.isSpeakerphoneOn();

      // Then all calls should be made
      expect(methodCallLog.length, 3);
      expect(methodCallLog.every((call) => call.method == 'isSpeakerphoneOn'),
          true);
    });
  });
}
