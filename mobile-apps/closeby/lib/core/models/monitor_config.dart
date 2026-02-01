import 'package:equatable/equatable.dart';

class MonitorConfig extends Equatable {
  final double thresholdCry;
  final double thresholdFuss;
  final bool enableCamera;
  final bool enableAudio;
  final bool enableNotifications;

  const MonitorConfig({
    this.thresholdCry = 0.8,
    this.thresholdFuss = 0.6,
    this.enableCamera = true,
    this.enableAudio = true,
    this.enableNotifications = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'thresholdCry': thresholdCry,
      'thresholdFuss': thresholdFuss,
      'enableCamera': enableCamera,
      'enableAudio': enableAudio,
      'enableNotifications': enableNotifications,
    };
  }

  factory MonitorConfig.fromJson(Map<String, dynamic> json) {
    return MonitorConfig(
      thresholdCry: (json['thresholdCry'] as num?)?.toDouble() ?? 0.8,
      thresholdFuss: (json['thresholdFuss'] as num?)?.toDouble() ?? 0.6,
      enableCamera: json['enableCamera'] as bool? ?? true,
      enableAudio: json['enableAudio'] as bool? ?? true,
      enableNotifications: json['enableNotifications'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
        thresholdCry,
        thresholdFuss,
        enableCamera,
        enableAudio,
        enableNotifications,
      ];
}
