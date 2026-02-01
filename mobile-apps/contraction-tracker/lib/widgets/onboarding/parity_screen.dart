// lib/widgets/onboarding/parity_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../services/providers.dart';
import 'onboarding_progress_bar.dart';
import 'icon_circle.dart';
import 'gradient_button.dart';
import '../contraction_tracker_screen.dart';
// ignore: unused_import
import 'package:flutter_application_1/theme/color_extensions.dart';

class ParityScreen extends ConsumerStatefulWidget {
  const ParityScreen({super.key});

  @override
  ConsumerState<ParityScreen> createState() => _ParityScreenState();
}

class _ParityScreenState extends ConsumerState<ParityScreen> {
  String? _selectedParity;

  final List<Map<String, String>> _parityOptions = [
    {'value': 'first', 'label': 'First Child', 'emoji': '👶'},
    {'value': 'second', 'label': 'Second Child', 'emoji': '👶👶'},
    {'value': 'third', 'label': 'Third Child', 'emoji': '👶👶👶'},
    {'value': 'fourth_or_more', 'label': 'Fourth or More', 'emoji': '👶👶👶+'},
  ];

  Future<void> _continue() async {
    if (_selectedParity != null) {
      final onboardingService = ref.read(onboardingServiceProvider);
      await onboardingService.saveParity(_selectedParity!);
    }
    await _completeOnboarding();
  }

  Future<void> _skip() async {
    await _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    final onboardingService = ref.read(onboardingServiceProvider);
    await onboardingService.setOnboardingComplete(true);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const ContractionTrackerScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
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
            const OnboardingProgressBar(currentStep: 4),
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const IconCircle(icon: Icons.family_restroom),
                    const SizedBox(height: 32),
                    Text(
                      'Number of Children',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: colors.headerText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Help us personalize your experience',
                      style: TextStyle(
                        fontSize: 15,
                        color: colors.placeholder,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    ..._parityOptions.map((option) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildParityCard(
                            option['value']!,
                            option['label']!,
                            option['emoji']!,
                            colors,
                          ),
                        )),
                    const SizedBox(height: 16),
                    GradientButton(
                      text: 'Continue to App',
                      icon: Icons.arrow_forward,
                      onPressed: _selectedParity != null ? _continue : null,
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

  Widget _buildParityCard(
      String value, String label, String emoji, AppThemeColors colors) {
    final isSelected = _selectedParity == value;

    return InkWell(
      onTap: () => setState(() => _selectedParity = value),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? colors.accent : colors.tableBorder,
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: colors.accent.withValues(alpha: 0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? colors.accent : colors.tableBorder,
                  width: 2,
                ),
                gradient: isSelected ? colors.buttonGradient : null,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Text(
              emoji,
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: colors.bodyText,
                ),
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
