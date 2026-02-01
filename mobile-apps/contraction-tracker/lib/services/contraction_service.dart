// lib/services/contraction_service.dart
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/contraction.dart';

class ContractionService extends ChangeNotifier {
  final Box<Contraction> _box;
  final Box _stateBox;

  // Constructor with dependency injection
  // Allows passing mock boxes for testing, or uses real boxes by default
  ContractionService({
    Box<Contraction>? contractionBox,
    Box? stateBox,
  })  : _box = contractionBox ?? Hive.box<Contraction>('contractionsBox'),
        _stateBox = stateBox ?? Hive.box('appState');

  // Timer persistence
  DateTime? get savedStartTime => _stateBox.get('startTime') as DateTime?;
  set savedStartTime(DateTime? time) {
    if (time == null) {
      _stateBox.delete('startTime');
    } else {
      _stateBox.put('startTime', time);
    }
    notifyListeners();
  }

  bool get isTiming => _stateBox.get('isTiming', defaultValue: false) as bool;
  set isTiming(bool value) {
    _stateBox.put('isTiming', value);
    notifyListeners();
  }

  List<Contraction> getContractions() {
    final list = _box.values.toList();
    list.sort((a, b) => b.startTime.compareTo(a.startTime)); // newest first
    return list;
  }

  void addContraction(DateTime start, DateTime stop) {
    if (stop.isBefore(start)) {
      throw Exception('Stop time cannot be before start time');
    }
    final c = Contraction(startTime: start, stopTime: stop);
    _box.add(c);
    notifyListeners();
  }

  Future<void> updateContraction(Contraction c,
      {DateTime? startTime, Duration? duration, String? note}) async {
    if (startTime != null) {
      c.startTime = startTime;
    }
    if (duration != null) {
      c.stopTime =
          c.startTime.add(duration); // Update stopTime based on new duration
    }
    if (note != null) {
      c.note = note;
    }
    await c.save();
    notifyListeners();
  }

  Future<void> deleteContraction(Contraction c) async {
    await c.delete();
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _box.clear();
    await _stateBox.clear();
    notifyListeners();
  }

  int getContractionCount() => _box.length;

  String getAverageDuration() {
    if (_box.isEmpty) return '—';
    final total = _box.values.fold<int>(0, (s, c) => s + c.duration.inSeconds);
    final avg = (total / _box.length).round();
    return _formatDurationShort(Duration(seconds: avg));
  }

  String getAverageInterval() {
    final contractions = getContractions();
    if (contractions.length < 2) return '—';

    final intervals = <int>[];
    for (int i = 1; i < contractions.length; i++) {
      final prev = contractions[i].startTime;
      final curr = contractions[i - 1].startTime;
      final diff = curr.difference(prev);
      if (!diff.isNegative) {
        intervals.add(diff.inSeconds);
      }
    }

    if (intervals.isEmpty) return '—';
    final avg = (intervals.reduce((a, b) => a + b) / intervals.length).round();
    return _formatDurationShort(Duration(seconds: avg));
  }

  String _formatDurationShort(Duration d) {
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
    if (d.inMinutes > 0) return '${d.inMinutes}m ${d.inSeconds.remainder(60)}s';
    return '${d.inSeconds}s';
  }

  // Configurable thresholds for 5-1-1 Rule (defaults to medical standard)
  Duration ruleMinDuration = const Duration(seconds: 45);
  Duration ruleMinInterval = const Duration(seconds: 60); // 1 minute
  Duration ruleMaxInterval = const Duration(seconds: 420); // 7 minutes
  Duration ruleMinPatternSpan = const Duration(minutes: 30);
  int ruleMinContractions = 3;

  bool check511Rule() {
    final all = getContractions(); // Sorted newest first
    if (all.isEmpty) return false;

    final now = DateTime.now();
    // Use a slightly larger window than the pattern span to catch relevant contractions
    final windowStart = now.subtract(ruleMinPatternSpan * 2);

    // Filter contractions in the relevant window
    final recent = all.where((c) => c.startTime.isAfter(windowStart)).toList();

    // Need enough data points to establish a pattern.
    if (recent.length < ruleMinContractions) return false;

    // Check if the span covers a reasonable period to establish a pattern
    // Oldest in the list is the last item (since sorted newest first)
    final oldest = recent.last.startTime;
    final span = recent.first.startTime.difference(oldest);

    // Require minimum span of data to establish a pattern
    if (span < ruleMinPatternSpan) return false;

    // Calculate averages
    int totalDurationSec = 0;
    List<int> intervalsSec = [];

    for (int i = 0; i < recent.length; i++) {
      totalDurationSec += recent[i].duration.inSeconds;

      if (i < recent.length - 1) {
        final interval =
            recent[i].startTime.difference(recent[i + 1].startTime);
        intervalsSec.add(interval.inSeconds);
      }
    }

    final avgDurationSec = totalDurationSec / recent.length;
    final avgIntervalSec = intervalsSec.isEmpty
        ? 0
        : intervalsSec.reduce((a, b) => a + b) / intervalsSec.length;

    // Check criteria against configurable thresholds
    final isFrequencyMet = avgIntervalSec >= ruleMinInterval.inSeconds &&
        avgIntervalSec <= ruleMaxInterval.inSeconds;
    final isDurationMet = avgDurationSec >= ruleMinDuration.inSeconds;

    return isFrequencyMet && isDurationMet;
  }
}
