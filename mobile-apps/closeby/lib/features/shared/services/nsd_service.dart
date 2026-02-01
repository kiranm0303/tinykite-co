import 'dart:async';

/// Represents a discovered network service
class DiscoveredService {
  final String name;
  final String host;
  final int port;

  const DiscoveredService({
    required this.name,
    required this.host,
    required this.port,
  });

  String get streamUrl => 'http://$host:$port/live';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiscoveredService &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          host == other.host &&
          port == other.port;

  @override
  int get hashCode => name.hashCode ^ host.hashCode ^ port.hashCode;

  @override
  String toString() => 'DiscoveredService($name, $host:$port)';
}

/// Abstract interface for Network Service Discovery
abstract class NsdService {
  /// Register a service on the network
  Future<void> register({
    required String serviceName,
    required String serviceType,
    required int port,
  });

  /// Unregister the currently registered service
  Future<void> unregister();

  /// Start discovering services
  Future<void> startDiscovery(String serviceType);

  /// Stop discovering services
  Future<void> stopDiscovery();

  /// Stream of discovered services
  Stream<DiscoveredService> get discoveredServices;

  /// Stream of services that are no longer available
  Stream<DiscoveredService> get lostServices;
}
