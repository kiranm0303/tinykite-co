import 'dart:async';
import 'package:nsd/nsd.dart' as nsd;
import 'nsd_service.dart';

class NsdServiceImpl implements NsdService {
  final _discoveredController = StreamController<DiscoveredService>.broadcast();
  final _lostController = StreamController<DiscoveredService>.broadcast();

  nsd.Registration? _registration;
  nsd.Discovery? _discovery;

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
    try {
      _registration = await nsd.register(
        nsd.Service(
          name: serviceName,
          type: serviceType,
          port: port,
        ),
      );
    } catch (e) {
      throw Exception('Failed to register service: $e');
    }
  }

  @override
  Future<void> unregister() async {
    if (_registration != null) {
      try {
        await nsd.unregister(_registration!);
        _registration = null;
      } catch (e) {
        // Ignore unregister errors
      }
    }
  }

  @override
  Future<void> startDiscovery(String serviceType) async {
    try {
      final discovery = await nsd.startDiscovery(serviceType);
      _discovery = discovery;

      discovery.addServiceListener((service, status) {
        if (status == nsd.ServiceStatus.found) {
          _handleServiceFound(service);
        } else if (status == nsd.ServiceStatus.lost) {
          _handleServiceLost(service);
        }
      });
    } catch (e) {
      throw Exception('Failed to start discovery: $e');
    }
  }

  @override
  Future<void> stopDiscovery() async {
    if (_discovery != null) {
      try {
        await nsd.stopDiscovery(_discovery!);
        _discovery = null;
      } catch (e) {
        // Ignore stop errors
      }
    }
  }

  Future<void> _handleServiceFound(nsd.Service service) async {
    try {
      // Resolve the service to get host and port
      final resolved = await nsd.resolve(service);

      if (resolved.host != null && resolved.port != null) {
        final discovered = DiscoveredService(
          name: resolved.name ?? 'Unknown',
          host: resolved.host!,
          port: resolved.port!,
        );
        _discoveredController.add(discovered);
      }
    } catch (e) {
      // Ignore resolution errors
    }
  }

  void _handleServiceLost(nsd.Service service) {
    // For lost services, we may not have full info, so create a partial entry
    final lost = DiscoveredService(
      name: service.name ?? 'Unknown',
      host: '',
      port: 0,
    );
    _lostController.add(lost);
  }

  void dispose() {
    _discoveredController.close();
    _lostController.close();
  }
}
