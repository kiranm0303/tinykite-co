import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/monitor_config.dart';
import '../models/server_info.dart';
import '../models/closeby_event.dart';

class ClosebyPlatform {
  static const MethodChannel _methodChannel = MethodChannel('closeby/core');
  static const EventChannel _eventChannel = EventChannel('closeby/events');

  static final ClosebyPlatform instance = ClosebyPlatform._();

  ClosebyPlatform._();

  Stream<ClosebyEvent>? _eventsStream;
  
  // Web specific
  WebSocketChannel? _webSocket;
  final StreamController<ClosebyEvent> _webEventController = StreamController.broadcast();

  Stream<ClosebyEvent> get events {
    if (kIsWeb) {
      return _webEventController.stream;
    }
    _eventsStream ??= _eventChannel
        .receiveBroadcastStream()
        .map((dynamic event) => _parseEvent(event));
    return _eventsStream!;
  }

  ClosebyEvent _parseEvent(dynamic event) {
    try {
      if (event is String) {
        return ClosebyEvent.fromJson(jsonDecode(event));
      } else if (event is Map) {
        // Safe cast for Map<Object?, Object?> -> Map<String, dynamic>
        final safeMap = event.map((key, value) => MapEntry(key.toString(), value));
        return ClosebyEvent.fromJson(Map<String, dynamic>.from(safeMap));
      }
      return ClosebyEvent(
        type: ClosebyEventType.unknown,
        timestamp: DateTime.now(),
        payload: {'raw': event},
      );
    } catch (e) {
      return ClosebyEvent(
        type: ClosebyEventType.unknown,
        timestamp: DateTime.now(),
        payload: {'error': e.toString(), 'raw': event.toString()},
      );
    }
  }

  /// Starts the Monitor Service (Camera, Audio, ML) with the given config.
  Future<void> monitorStart(MonitorConfig config) async {
    if (kIsWeb) throw UnsupportedError('Monitor role not supported on Web');
    await _methodChannel.invokeMethod('monitorStart', config.toJson());
  }

  /// Stops the Monitor Service.
  Future<void> monitorStop() async {
    if (kIsWeb) return;
    await _methodChannel.invokeMethod('monitorStop');
  }

  /// Starts the Network Server to accept Viewer connections.
  /// Returns the ServerInfo needed for pairing.
  Future<ServerInfo> networkStartServer() async {
    if (kIsWeb) throw UnsupportedError('Monitor Server not supported on Web');
    final result = await _methodChannel.invokeMethod('networkStartServer');
    if (result == null) {
      throw Exception('Failed to start server: returned null');
    }
    return ServerInfo.fromJson(Map<String, dynamic>.from(result));
  }

  /// Stops the Network Server.
  Future<void> networkStopServer() async {
    if (kIsWeb) return;
    await _methodChannel.invokeMethod('networkStopServer');
  }

  /// Connects a Viewer to a Monitor Server.
  Future<void> networkConnect(ServerInfo serverInfo) async {
    if (kIsWeb) {
      // Close existing connection if any
      if (_webSocket != null) {
        await _webSocket!.sink.close();
      }

      // Connect via WebSocket (ws://ip:port/ws)
      final uri = Uri.parse('ws://${serverInfo.ip}:${serverInfo.port}/ws');
      print('Connecting to WebSocket on Web: $uri');

      _webSocket = WebSocketChannel.connect(uri);

      // Pipe events
      _webSocket!.stream.listen(
        (message) {
          print('Web WebSocket Received: $message');
          _webEventController.add(_parseEvent(message));
        },
        onError: (e) {
          print('Web WebSocket Error: $e');
          _webEventController.addError(e);
        },
        onDone: () {
          print('Web WebSocket Closed');
        },
      );
      return;
    }

    await _methodChannel.invokeMethod('networkConnect', serverInfo.toJson());
  }

  /// Toggle speakerphone for VoIP audio (Android only)
  Future<void> setSpeakerphone(bool enabled) async {
    if (kIsWeb) return;
    await _methodChannel.invokeMethod('setSpeakerphone', {'enabled': enabled});
  }

  /// Check if speakerphone is enabled (Android only)
  Future<bool> isSpeakerphoneOn() async {
    if (kIsWeb) return false;
    final result = await _methodChannel.invokeMethod('isSpeakerphoneOn');
    return result as bool? ?? false;
  }
}
