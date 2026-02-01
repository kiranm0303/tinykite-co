// lib/widgets/onboarding/due_date_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/providers.dart';
import 'onboarding_progress_bar.dart';
import 'icon_circle.dart';
import 'gradient_button.dart';
import 'parity_screen.dart';
// ignore: unused_import
import 'package:flutter_application_1/theme/color_extensions.dart';

enum DateType { lmd, dueDate }

class DueDateScreen extends ConsumerStatefulWidget {
  const DueDateScreen({super.key});

  @override
  ConsumerState<DueDateScreen> createState() => _DueDateScreenState();
}

class _DueDateScreenState extends ConsumerState<DueDateScreen> {
  DateType _selectedType = DateType.lmd;
  DateTime? _selectedDate;
  DateTime? _calculatedDueDate;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 1);
    final lastDate = DateTime(now.year + 1);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        final colors = Theme.of(context).extension<AppThemeColors>()!;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: colors.accent,
              onPrimary: Colors.white,
              surface: colors.surface,
              onSurface: colors.bodyText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        if (_selectedType == DateType.lmd) {
          final onboardingService = ref.read(onboardingServiceProvider);
          _calculatedDueDate =
              onboardingService.calculateDueDateFromLMD(picked);
        } else {
          _calculatedDueDate = null;
        }
      });
    }
  }

  Future<void> _continue() async {
    if (_selectedDate != null) {
      final onboardingService = ref.read(onboardingServiceProvider);
      if (_selectedType == DateType.lmd) {
        await onboardingService.saveLMD(_selectedDate!);
      } else {
        await onboardingService.saveDueDate(_selectedDate!);
      }
    }
    _navigateToNext();
  }

  void _skip() {
    _navigateToNext();
  }

  void _navigateToNext() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const ParityScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          var tween =
              Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppThemeColors>()!;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            const OnboardingProgressBar(currentStep: 3),
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const IconCircle(icon: Icons.calendar_today),
                    const SizedBox(height: 32),
                    Text(
                      'Due Date',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: colors.headerText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Help us track your pregnancy',
                      style: TextStyle(
                        fontSize: 15,
                        color: colors.placeholder,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Choose Option',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.bodyText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildRadioOption(
                      DateType.lmd,
                      'Last Menstrual Date (LMD)',
                      colors,
                    ),
                    const SizedBox(height: 12),
                    _buildRadioOption(
                      DateType.dueDate,
                      'Due Date',
                      colors,
                    ),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Select Date',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.bodyText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.tableBorder),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today,
                                color: colors.accent, size: 20),
                            const SizedBox(width: 12),
                            Text(
                              _selectedDate != null
                                  ? DateFormat('MMM dd, yyyy')
                                      .format(_selectedDate!)
                                  : 'Pick a date',
                              style: TextStyle(
                                fontSize: 16,
                                color: _selectedDate != null
                                    ? colors.bodyText
                                    : colors.placeholder,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_calculatedDueDate != null) ...[
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: colors.accent.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline,
                                color: colors.accent, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Calculated Due Date',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: colors.bodyText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormat('MMMM dd, yyyy')
                                        .format(_calculatedDueDate!),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: colors.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    GradientButton(
                      text: 'Continue',
                      icon: Icons.arrow_forward,
                      onPressed: _selectedDate != null ? _continue : null,
                    ),
                    const SizedBox(height: 16),
                    _HoverTextButton(
                      onPressed: _skip,
                      text: 'Skip for now',
                      colors: colors,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioOption(DateType type, String label, AppThemeColors colors) {
    final isSelected = _selectedType == type;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedType = type;
          _calculatedDueDate = null;
          if (_selectedDate != null && type == DateType.lmd) {
            final onboardingService = ref.read(onboardingServiceProvider);
            _calculatedDueDate =
                onboardingService.calculateDueDateFromLMD(_selectedDate!);
          }
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colors.accent : colors.tableBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? colors.accent : colors.tableBorder,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.accent,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: colors.bodyText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoverTextButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String text;
  final AppThemeColors colors;

  const _HoverTextButton({
    required this.onPressed,
    required this.text,
    required this.colors,
  });

  @override
  State<_HoverTextButton> createState() => _HoverTextButtonState();
}

class _HoverTextButtonState extends State<_HoverTextButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _isHovered
              ? widget.colors.accent.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: TextButton(
          onPressed: widget.onPressed,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            widget.text,
            style: TextStyle(
              fontSize: 15,
              color: _isHovered ? widget.colors.accent : widget.colors.bodyText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
