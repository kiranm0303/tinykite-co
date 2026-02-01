import 'package:baby_monitor/features/monitor/logic/discovery_state.dart';
import 'package:baby_monitor/features/shared/services/nsd_service.dart';
import 'package:baby_monitor/features/shared/services/nsd_service_mock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DiscoveryNotifier', () {
    late MockNsdService mockNsdService;
    late DiscoveryNotifier notifier;

    setUp(() {
      mockNsdService = MockNsdService();
      notifier = DiscoveryNotifier(nsdService: mockNsdService);
    });

    tearDown(() {
      notifier.dispose();
      mockNsdService.dispose();
    });

    test('initial state should be empty and not scanning', () {
      expect(notifier.state.isScanning, false);
      expect(notifier.state.services, isEmpty);
      expect(notifier.state.error, null);
    });

    test('startDiscovery should set isScanning to true', () async {
      await notifier.startDiscovery();

      expect(notifier.state.isScanning, true);
      expect(notifier.state.error, null);
    });

    test('should add discovered services to the list', () async {
      await notifier.startDiscovery();

      // Emit a discovered service
      const testService = DiscoveredService(
        name: 'BabyCam-1234',
        host: '192.168.1.100',
        port: 8080,
      );

      mockNsdService.emitDiscoveredService(testService);

      // Wait for stream events to be processed
      await Future.delayed(const Duration(milliseconds: 200));
      await pumpEventQueue();

      expect(notifier.state.services.length, 1);
      expect(notifier.state.services.first.name, 'BabyCam-1234');
      expect(notifier.state.services.first.host, '192.168.1.100');
      expect(notifier.state.services.first.port, 8080);
    });

    test('should not add duplicate services', () async {
      await notifier.startDiscovery();

      const testService = DiscoveredService(
        name: 'BabyCam-1234',
        host: '192.168.1.100',
        port: 8080,
      );

      // Emit the same service twice
      mockNsdService.emitDiscoveredService(testService);
      await Future.delayed(const Duration(milliseconds: 200));
      await pumpEventQueue();

      mockNsdService.emitDiscoveredService(testService);
      await Future.delayed(const Duration(milliseconds: 200));
      await pumpEventQueue();

      expect(notifier.state.services.length, 1);
    });

    test('should remove lost services', () async {
      await notifier.startDiscovery();

      const testService = DiscoveredService(
        name: 'BabyCam-1234',
        host: '192.168.1.100',
        port: 8080,
      );

      // Add service
      mockNsdService.emitDiscoveredService(testService);
      await Future.delayed(const Duration(milliseconds: 200));
      await pumpEventQueue();
      expect(notifier.state.services.length, 1);

      // Remove service
      mockNsdService.emitLostService(testService);
      await Future.delayed(const Duration(milliseconds: 200));
      await pumpEventQueue();
      expect(notifier.state.services.length, 0);
    });

    test('stopDiscovery should clear state', () async {
      await notifier.startDiscovery();

      const testService = DiscoveredService(
        name: 'BabyCam-1234',
        host: '192.168.1.100',
        port: 8080,
      );

      mockNsdService.emitDiscoveredService(testService);
      await Future.delayed(const Duration(milliseconds: 200));
      await pumpEventQueue();

      await notifier.stopDiscovery();

      expect(notifier.state.isScanning, false);
      expect(notifier.state.services, isEmpty);
    });
  });

  group('DiscoveredService', () {
    test('should generate correct stream URL', () {
      const service = DiscoveredService(
        name: 'BabyCam-1234',
        host: '192.168.1.100',
        port: 8080,
      );

      expect(service.streamUrl, 'http://192.168.1.100:8080/live');
    });

    test('should handle equality correctly', () {
      const service1 = DiscoveredService(
        name: 'BabyCam-1234',
        host: '192.168.1.100',
        port: 8080,
      );

      const service2 = DiscoveredService(
        name: 'BabyCam-1234',
        host: '192.168.1.100',
        port: 8080,
      );

      const service3 = DiscoveredService(
        name: 'BabyCam-5678',
        host: '192.168.1.101',
        port: 8081,
      );

      expect(service1, service2);
      expect(service1, isNot(service3));
    });
  });
}
