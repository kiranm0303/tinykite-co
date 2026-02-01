import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/monitor_config.dart';
import '../../../../core/models/server_info.dart';
import '../../../../core/models/closeby_event.dart';
import '../../../../core/platform/closeby_platform.dart';

class MonitorState {
  final bool isInitializing;
  final bool isRunning;
  final ServerInfo? serverInfo;
  final ClosebyEvent? lastEvent;
  final String? error;

  const MonitorState({
    this.isInitializing = false,
    this.isRunning = false,
    this.serverInfo,
    this.lastEvent,
    this.error,
  });

  MonitorState copyWith({
    bool? isInitializing,
    bool? isRunning,
    ServerInfo? serverInfo,
    ClosebyEvent? lastEvent,
    String? error,
  }) {
    return MonitorState(
      isInitializing: isInitializing ?? this.isInitializing,
      isRunning: isRunning ?? this.isRunning,
      serverInfo: serverInfo ?? this.serverInfo,
      lastEvent: lastEvent ?? this.lastEvent,
      error: error,
    );
  }
}

class MonitorNotifier extends StateNotifier<MonitorState> {
  MonitorNotifier() : super(const MonitorState()) {
    _listenToEvents();
  }

  void _listenToEvents() {
    ClosebyPlatform.instance.events.listen((event) {
      state = state.copyWith(lastEvent: event);
    });
  }

  Future<void> startMonitor() async {
    state = state.copyWith(isInitializing: true, error: null);

    try {
      // 1. Start Native Monitor Service
      await ClosebyPlatform.instance.monitorStart(
        const MonitorConfig(
          enableCamera: true,
          enableAudio: true,
        ),
      );

      // 2. Start Native Network Server
      final info = await ClosebyPlatform.instance.networkStartServer();

      state = state.copyWith(
        isInitializing: false,
        isRunning: true,
        serverInfo: info,
      );
    } catch (e) {
      state = state.copyWith(
        isInitializing: false,
        error: e.toString(),
      );
    }
  }

  Future<void> stopMonitor() async {
    try {
      await ClosebyPlatform.instance.networkStopServer();
      await ClosebyPlatform.instance.monitorStop();
      state = const MonitorState();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final monitorProvider =
    StateNotifierProvider<MonitorNotifier, MonitorState>((ref) {
  return MonitorNotifier();
});
