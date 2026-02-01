import 'package:equatable/equatable.dart';

enum ClosebyEventType {
  state,
  alert,
  telemetry,
  unknown;

  static ClosebyEventType fromString(String value) {
    return ClosebyEventType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ClosebyEventType.unknown,
    );
  }
}

class ClosebyEvent extends Equatable {
  final ClosebyEventType type;
  final DateTime timestamp;
  final Map<String, dynamic> payload;

  const ClosebyEvent({
    required this.type,
    required this.timestamp,
    required this.payload,
  });

  factory ClosebyEvent.fromJson(Map<String, dynamic> json) {
    return ClosebyEvent(
      type: ClosebyEventType.fromString(json['type'] as String? ?? 'unknown'),
      timestamp: DateTime.parse(
          json['timestamp'] as String? ?? DateTime.now().toIso8601String()),
      payload: json['payload'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'payload': payload,
    };
  }

  @override
  List<Object?> get props => [type, timestamp, payload];
}
