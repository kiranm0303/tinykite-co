// lib/widgets/contraction_tracker_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/contraction_service.dart';
import '../services/providers.dart';
import '../models/contraction.dart';
import '../theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'settings_screen.dart';
// ignore: unused_import
import 'package:flutter_application_1/theme/color_extensions.dart';

class ContractionTrackerScreen extends ConsumerStatefulWidget {
  const ContractionTrackerScreen({super.key});

  @override
  ConsumerState<ContractionTrackerScreen> createState() =>
      _ContractionTrackerScreenState();
}

class _ContractionTrackerScreenState
    extends ConsumerState<ContractionTrackerScreen> {
  Timer? _timer;
  DateTime? _startTime;
  bool _isTiming = false;
  Duration _elapsedTime = Duration.zero;
  bool _clearInProgress = false;

  @override
  void initState() {
    super.initState();
    _loadSavedTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _loadSavedTimer() {
    final service = ref.read(contractionServiceProvider);
    if (service.isTiming && service.savedStartTime != null) {
      setState(() {
        _isTiming = true;
        _startTime = service.savedStartTime;
        _elapsedTime = DateTime.now().difference(_startTime!);
      });
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isTiming || !mounted) return;
      setState(() {
        _elapsedTime = DateTime.now().difference(_startTime!);
      });
    });
  }

  Future<void> _showClearDialog() async {
    if (_clearInProgress) return;

    final scaffold = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text(
            'Are you sure you want to delete all contraction history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Yes',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color:
                        Theme.of(context).extension<AppThemeColors>()!.danger)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _clearInProgress = true);

    try {
      final service = ref.read(contractionServiceProvider);
      await service.clearAll();

      if (!mounted) return;

      setState(() {
        _isTiming = false;
        _startTime = null;
        _elapsedTime = Duration.zero;
        _timer?.cancel();
      });

      scaffold.showSnackBar(
        const SnackBar(content: Text('History cleared!')),
      );
    } finally {
      if (mounted) setState(() => _clearInProgress = false);
    }
  }

  void _toggleContraction() {
    final service = ref.read(contractionServiceProvider);
    if (_isTiming) {
      _stopContraction(service);
    } else {
      _startContraction(service);
    }
  }

  void _startContraction(ContractionService service) {
    final now = DateTime.now();
    setState(() {
      _isTiming = true;
      _startTime = now;
      _elapsedTime = Duration.zero;
    });

    service.isTiming = true;
    service.savedStartTime = now;
    _startTimer();
  }

  void _stopContraction(ContractionService service) {
    if (_startTime == null) return;

    final stopTime = DateTime.now();
    try {
      service.addContraction(_startTime!, stopTime);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
      return;
    }

    service.isTiming = false;
    service.savedStartTime = null;

    setState(() {
      _isTiming = false;
      _startTime = null;
      _elapsedTime = Duration.zero;
    });
    _timer?.cancel();

    // Check for 5-1-1 Rule
    if (service.check511Rule()) {
      final onboardingService = ref.read(onboardingServiceProvider);
      final weeks = onboardingService.getGestationalAgeInWeeks();

      if (mounted) {
        _showLaborAlertDialog(weeks);
      }
    }
  }

  void _showLaborAlertDialog(int weeks) {
    final isFullTerm = weeks >= 36;
    final colors = Theme.of(context).extension<AppThemeColors>()!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: colors.danger, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isFullTerm ? 'Hospital Alert' : 'Pre-term Warning',
                style: TextStyle(
                  color: colors.headerText,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isFullTerm
                  ? '5-1-1 Rule Met. You may be in active labor.'
                  : 'Warning: Regular contractions detected before 36 weeks.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colors.bodyText,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isFullTerm
                  ? 'Please consult your doctor or go to the hospital immediately.'
                  : 'Please contact your doctor immediately.',
              style: TextStyle(
                fontSize: 14,
                color: colors.bodyText,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 20, color: colors.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This app is for tracking purposes only. Always consult a medical professional.',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.accent,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Dismiss', style: TextStyle(color: colors.placeholder)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: colors.danger,
            ),
            child: const Text('I Understand'),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
      IconData icon, String label, String value, AppThemeColors colors) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: colors.cardBg,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: colors.cardShadowColor.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: colors.accent),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: colors.placeholder,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colors.headerText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDurationDynamic(Duration d) {
    if (d.inHours > 0) {
      final h = d.inHours;
      final m = d.inMinutes.remainder(60);
      final s = d.inSeconds.remainder(60);
      return '${h}h:${m}m:${s}s';
    }
    if (d.inMinutes > 0) {
      final m = d.inMinutes;
      final s = d.inSeconds.remainder(60);
      return '${m}m:${s}s';
    }
    return '${d.inSeconds}s';
  }

  String _formatDurationShort(Duration d) {
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
    if (d.inMinutes > 0) {
      return d.inSeconds.remainder(60) > 0
          ? '${d.inMinutes}m ${d.inSeconds.remainder(60)}s'
          : '${d.inMinutes}m';
    }
    return '${d.inSeconds}s';
  }

  Future<void> _showEditContractionDialog(Contraction c) async {
    final service = ref.read(contractionServiceProvider);
    final colors = Theme.of(context).extension<AppThemeColors>()!;

    // Initial values
    DateTime newStartTime = c.startTime;
    Duration newDuration = c.duration;
    final noteController = TextEditingController(text: c.note);
    final durationMinController =
        TextEditingController(text: newDuration.inMinutes.toString());
    final durationSecController =
        TextEditingController(text: (newDuration.inSeconds % 60).toString());

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Edit Contraction'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Start Time
                ListTile(
                  title: const Text('Start Time'),
                  subtitle: Text(DateFormat('h:mm a').format(newStartTime)),
                  trailing: const Icon(Icons.edit),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(newStartTime),
                    );
                    if (time != null) {
                      setStateDialog(() {
                        newStartTime = DateTime(
                          newStartTime.year,
                          newStartTime.month,
                          newStartTime.day,
                          time.hour,
                          time.minute,
                        );
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                // Duration
                const Text('Duration',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: durationMinController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Minutes'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: durationSecController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Seconds'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Notes
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(labelText: 'Notes'),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _showDeleteConfirmation(c);
              },
              style: TextButton.styleFrom(foregroundColor: colors.danger),
              child: const Text('Delete'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final min = int.tryParse(durationMinController.text) ?? 0;
                final sec = int.tryParse(durationSecController.text) ?? 0;
                final newDur = Duration(minutes: min, seconds: sec);

                service.updateContraction(
                  c,
                  startTime: newStartTime,
                  duration: newDur,
                  note: noteController.text,
                );
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteConfirmation(Contraction c) async {
    final service = ref.read(contractionServiceProvider);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contraction?'),
        content: const Text('Are you sure you want to delete this entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
                foregroundColor:
                    Theme.of(context).extension<AppThemeColors>()!.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      service.deleteContraction(c);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(contractionServiceProvider);
    final newestFirst = service.getContractions();
    final displayed = newestFirst; // Already sorted newest first by service
    final colors = Theme.of(context).extension<AppThemeColors>()!;

    final themeMode = ref.watch(themeModeProvider);
    final isSmall = MediaQuery.of(context).size.width < 420;

    final onboardingService = ref.watch(onboardingServiceProvider);
    final parity = onboardingService.parity;

    String parityLabel = '';
    if (parity != null) {
      switch (parity) {
        case 'first':
          parityLabel = 'First Baby';
          break;
        case 'second':
          parityLabel = 'Second Baby';
          break;
        case 'third':
          parityLabel = 'Third Baby';
          break;
        case 'fourth_or_more':
          parityLabel = 'Fourth+ Baby';
          break;
        default:
          parityLabel = '';
      }
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contraction Tracker',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
            ),
            if (parityLabel.isNotEmpty)
              Text(
                parityLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .extension<AppThemeColors>()!
                          .placeholder,
                      fontSize: 12,
                    ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: _clearInProgress
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_outlined),
            onPressed: _clearInProgress ? null : _showClearDialog,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
            ),
            onPressed: () {
              final mode = ref.read(themeModeProvider);
              ref.read(themeModeProvider.notifier).state =
                  mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          final buttonSize = isSmall ? 170.0 : 220.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Center big button with progress arc — NO OUTER GLOW
                Center(
                  child: SizedBox(
                    width: buttonSize,
                    height: buttonSize,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // ✅ REMOVED: Outer radial glow

                        // Progress arc removed as per request

                        // Clickable center
                        GestureDetector(
                          onTap: _toggleContraction,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            width: buttonSize * 0.75,
                            height: buttonSize * 0.75,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient:
                                  _isTiming ? colors.buttonGradient : null,
                              color: _isTiming ? null : colors.cardBg,
                              boxShadow: [
                                BoxShadow(
                                  color: colors.cardShadowBase.withValues(
                                      alpha: _isTiming ? 0.25 : 0.12),
                                  blurRadius: _isTiming ? 30 : 16,
                                  spreadRadius: _isTiming ? 6 : 0,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _isTiming ? 'STOP' : 'START',
                                    style: TextStyle(
                                      color: _isTiming
                                          ? Colors.white
                                          : colors.headerText,
                                      fontWeight: FontWeight.w800,
                                      fontSize: isSmall ? 20 : 24,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  if (_isTiming)
                                    Text(
                                      _formatDurationDynamic(_elapsedTime),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // Compact stat cards
                Row(
                  children: [
                    _statCard(Icons.access_time, 'Duration Avg',
                        service.getAverageDuration(), colors),
                    _statCard(Icons.show_chart, 'Interval Avg',
                        service.getAverageInterval(), colors),
                    _statCard(Icons.grid_on, 'Count',
                        '${service.getContractionCount()}', colors),
                  ],
                ),

                const SizedBox(height: 18),

                // History header
                Text(
                  'History',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colors.headerText,
                  ),
                ),
                const SizedBox(height: 12),

                // History table
                Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.tableBorder),
                    boxShadow: [
                      BoxShadow(
                        color: colors.cardShadowColor.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: displayed.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Center(
                            child: Text(
                              'No contractions recorded yet',
                              style: TextStyle(
                                  color: colors.placeholder, fontSize: 16),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            // Header row
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 4),
                              decoration: BoxDecoration(
                                color: colors.tableHeaderBg,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(12)),
                              ),
                              child: const Row(
                                children: [
                                  Expanded(
                                      flex: 3,
                                      child: Text('Start',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12))),
                                  Expanded(
                                      flex: 3,
                                      child: Text('Duration',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12))),
                                  Expanded(
                                      flex: 3,
                                      child: Text('Interval',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12))),
                                  Expanded(
                                      flex: 5,
                                      child: Text('Notes',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12))),
                                ],
                              ),
                            ),

                            // Data rows
                            ...displayed.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final c = entry.value;
                              final isLast = idx == displayed.length - 1;

                              String intervalText = '—';
                              if (idx < displayed.length - 1) {
                                final prev = displayed[idx +
                                    1]; // Compare with older contraction (next in list)
                                final diff =
                                    c.startTime.difference(prev.startTime);
                                if (!diff.isNegative) {
                                  intervalText = _formatDurationShort(diff);
                                }
                              }

                              final localTime = c.startTime.toLocal();

                              return Dismissible(
                                key: Key(c.key.toString()),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  color: colors.danger,
                                  child: const Icon(Icons.delete,
                                      color: Colors.white),
                                ),
                                onDismissed: (direction) {
                                  service.deleteContraction(c);
                                },
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onLongPress: () =>
                                          _showEditContractionDialog(c),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12, horizontal: 4),
                                        decoration: BoxDecoration(
                                          color: colors.tableRowBg,
                                          borderRadius: isLast
                                              ? const BorderRadius.vertical(
                                                  bottom: Radius.circular(12))
                                              : null,
                                        ),
                                        child: Row(
                                          children: [
                                            // Start (24h Time)
                                            Expanded(
                                              flex: 3,
                                              child: Text(
                                                DateFormat('HH:mm')
                                                    .format(localTime),
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color: colors.bodyText,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),

                                            // Duration
                                            Expanded(
                                                flex: 3,
                                                child: Text(
                                                    _formatDurationShort(
                                                        c.duration),
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: colors.bodyText,
                                                        fontSize: 12))),

                                            // Interval
                                            Expanded(
                                                flex: 3,
                                                child: Text(intervalText,
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: colors.bodyText,
                                                        fontSize: 12))),

                                            // Notes — tap to edit
                                            Expanded(
                                              flex: 5,
                                              child: GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    c.isEditing = true;
                                                    WidgetsBinding.instance
                                                        .addPostFrameCallback(
                                                            (_) {
                                                      c.focusNode
                                                          .requestFocus();
                                                    });
                                                  });
                                                },
                                                child: c.isEditing
                                                    ? SizedBox(
                                                        height: 36,
                                                        child: TextField(
                                                          controller:
                                                              c.noteController,
                                                          focusNode:
                                                              c.focusNode,
                                                          onSubmitted: (_) =>
                                                              setState(() =>
                                                                  c.isEditing =
                                                                      false),
                                                          decoration:
                                                              const InputDecoration(
                                                                  border:
                                                                      InputBorder
                                                                          .none,
                                                                  isDense:
                                                                      true),
                                                          textAlign:
                                                              TextAlign.center,
                                                          autofocus: true,
                                                          style: TextStyle(
                                                              color: colors
                                                                  .bodyText,
                                                              fontSize: 12),
                                                        ),
                                                      )
                                                    : Row(
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              c.note.isEmpty
                                                                  ? 'Add note...'
                                                                  : c.note,
                                                              style: TextStyle(
                                                                color: c.note
                                                                        .isEmpty
                                                                    ? colors
                                                                        .placeholder
                                                                    : colors
                                                                        .bodyText,
                                                                fontStyle: c
                                                                        .note
                                                                        .isEmpty
                                                                    ? FontStyle
                                                                        .italic
                                                                    : null,
                                                                fontSize: 12,
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                          Icon(Icons.edit,
                                                              size: 14,
                                                              color: colors
                                                                  .placeholder
                                                                  .withValues(
                                                                      alpha:
                                                                          0.5)),
                                                          const SizedBox(
                                                              width: 8),
                                                        ],
                                                      ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (!isLast)
                                      Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: colors.tableBorder
                                            .withValues(alpha: 0.5),
                                      ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        }),
      ),
    );
  }
}
