// lib/widgets/onboarding/onboarding_progress_bar.dart
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
// ignore: unused_import
import 'package:flutter_application_1/theme/color_extensions.dart';

class OnboardingProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final Function(int)? onStepTapped;

  const OnboardingProgressBar({
    super.key,
    required this.currentStep,
    this.totalSteps = 4,
    this.onStepTapped,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppThemeColors>()!;
    final percentage = (currentStep / totalSteps * 100).toInt();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Step $currentStep of $totalSteps',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.bodyText,
                ),
              ),
              Text(
                '$percentage%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.bodyText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 8,
              child: Stack(
                children: [
                  // Background
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: colors.tableBorder.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  // Progress segments
                  Row(
                    children: List.generate(totalSteps, (index) {
                      final stepNumber = index + 1;
                      final isCompleted = stepNumber < currentStep;
                      final isCurrent = stepNumber == currentStep;
                      final isClickable = stepNumber <= currentStep;

                      return Expanded(
                        child: GestureDetector(
                          onTap: isClickable && onStepTapped != null
                              ? () => onStepTapped!(stepNumber)
                              : null,
                          child: MouseRegion(
                            cursor: isClickable && onStepTapped != null
                                ? SystemMouseCursors.click
                                : SystemMouseCursors.basic,
                            child: Container(
                              margin: EdgeInsets.only(
                                right: index < totalSteps - 1 ? 4 : 0,
                              ),
                              decoration: BoxDecoration(
                                gradient: isCompleted || isCurrent
                                    ? colors.buttonGradient
                                    : null,
                                color: isCompleted || isCurrent
                                    ? null
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
