import 'dart:async';
import 'nsd_service.dart';

/// Mock implementation of NsdService for testing
class MockNsdService implements NsdService {
  final _discoveredController = StreamController<DiscoveredService>.broadcast();
  final _lostController = StreamController<DiscoveredService>.broadcast();

  bool _isDiscovering = false;

  @override
  Stream<DiscoveredService> get discoveredServices =>
      _discoveredController.stream;

  @override
  Stream<DiscoveredService> get lostServices => _lostController.stream;

  @override
  Future<void> register({
    required String serviceName,
    required String serviceType,
    required int port,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
  }

  @override
  Future<void> unregister() async {
    await Future.delayed(const Duration(milliseconds: 50));
  }

  @override
  Future<void> startDiscovery(String serviceType) async {
    _isDiscovering = true;

    // Simulate discovering a service after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (_isDiscovering) {
        _discoveredController.add(
          const DiscoveredService(
            name: 'Closeby-Test',
            host: '192.168.1.100',
            port: 8080,
          ),
        );
      }
    });
  }

  @override
  Future<void> stopDiscovery() async {
    _isDiscovering = false;
  }

  /// Test helper to manually emit a discovered service
  void emitDiscoveredService(DiscoveredService service) {
    _discoveredController.add(service);
  }

  /// Test helper to manually emit a lost service
  void emitLostService(DiscoveredService service) {
    _lostController.add(service);
  }

  void dispose() {
    _discoveredController.close();
    _lostController.close();
  }
}
