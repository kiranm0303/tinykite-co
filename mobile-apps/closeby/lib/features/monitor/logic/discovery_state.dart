import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/services/nsd_service.dart';
import '../../shared/services/nsd_service_impl.dart';

class DiscoveryState {
  final bool isScanning;
  final List<DiscoveredService> services;
  final String? error;

  const DiscoveryState({
    this.isScanning = false,
    this.services = const [],
    this.error,
  });

  DiscoveryState copyWith({
    bool? isScanning,
    List<DiscoveredService>? services,
    String? error,
  }) {
    return DiscoveryState(
      isScanning: isScanning ?? this.isScanning,
      services: services ?? this.services,
      error: error,
    );
  }
}

class DiscoveryNotifier extends StateNotifier<DiscoveryState> {
  final NsdService _nsdService;
  StreamSubscription<DiscoveredService>? _discoverySubscription;
  StreamSubscription<DiscoveredService>? _lostSubscription;

  DiscoveryNotifier({NsdService? nsdService})
      : _nsdService = nsdService ?? NsdServiceImpl(),
        super(const DiscoveryState());

  Future<void> startDiscovery() async {
    state = state.copyWith(isScanning: true, error: null, services: []);

    try {
      // Subscribe to discovered services
      _discoverySubscription = _nsdService.discoveredServices.listen(
        (service) {
          final currentServices = List<DiscoveredService>.from(state.services);

          // Only add if not already in list
          if (!currentServices.any((s) => s.name == service.name)) {
            currentServices.add(service);
            state = state.copyWith(services: currentServices);
          }
        },
        onError: (error) {
          state = state.copyWith(error: error.toString());
        },
      );

      // Subscribe to lost services
      _lostSubscription = _nsdService.lostServices.listen(
        (service) {
          final currentServices = List<DiscoveredService>.from(state.services);
          currentServices.removeWhere((s) => s.name == service.name);
          state = state.copyWith(services: currentServices);
        },
      );

      // Start discovery
      await _nsdService.startDiscovery('_baby-mon._tcp');
    } catch (e) {
      state = state.copyWith(
        isScanning: false,
        error: e.toString(),
      );
    }
  }

  Future<void> stopDiscovery() async {
    try {
      await _discoverySubscription?.cancel();
      await _lostSubscription?.cancel();
      _discoverySubscription = null;
      _lostSubscription = null;

      await _nsdService.stopDiscovery();

      state = const DiscoveryState();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  @override
  void dispose() {
    _discoverySubscription?.cancel();
    _lostSubscription?.cancel();
    _nsdService.stopDiscovery();
    super.dispose();
  }
}

final discoveryProvider =
    StateNotifierProvider<DiscoveryNotifier, DiscoveryState>(
  (ref) => DiscoveryNotifier(),
);
