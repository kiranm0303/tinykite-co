import 'package:equatable/equatable.dart';

class ServerInfo extends Equatable {
  final String ip;
  final int port;
  final String deviceId;
  final String fingerprint;
  final List<String> capabilities;
  final int? videoPort;

  const ServerInfo({
    required this.ip,
    required this.port,
    required this.deviceId,
    required this.fingerprint,
    this.capabilities = const [],
    this.videoPort,
  });

  ServerInfo copyWith({
    String? ip,
    int? port,
    String? deviceId,
    String? fingerprint,
    List<String>? capabilities,
    int? videoPort,
  }) {
    return ServerInfo(
      ip: ip ?? this.ip,
      port: port ?? this.port,
      deviceId: deviceId ?? this.deviceId,
      fingerprint: fingerprint ?? this.fingerprint,
      capabilities: capabilities ?? this.capabilities,
      videoPort: videoPort ?? this.videoPort,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ip': ip,
      'port': port,
      'deviceId': deviceId,
      'fingerprint': fingerprint,
      'capabilities': capabilities,
      if (videoPort != null) 'videoPort': videoPort,
    };
  }

  factory ServerInfo.fromJson(Map<String, dynamic> json) {
    return ServerInfo(
      ip: json['ip'] as String,
      port: json['port'] as int,
      deviceId: json['deviceId'] as String,
      fingerprint: json['fingerprint'] as String,
      capabilities:
          (json['capabilities'] as List<dynamic>?)?.cast<String>() ?? const [],
      videoPort: json['videoPort'] as int?,
    );
  }

  String get videoUrl {
    if (videoPort == null) return '';
    return 'http://$ip:$videoPort/live';
  }

  @override
  List<Object?> get props => [ip, port, deviceId, fingerprint, capabilities, videoPort];
}
