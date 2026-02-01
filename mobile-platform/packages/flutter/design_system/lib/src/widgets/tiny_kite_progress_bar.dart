import 'package:flutter/material.dart';
import '../../design_system.dart';

class TinyKiteProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final Function(int)? onStepTapped;

  const TinyKiteProgressBar({
    super.key,
    required this.currentStep,
    this.totalSteps = 4,
    this.onStepTapped,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TinyKiteTheme.of(context).colors;
    final typography = TinyKiteTheme.of(context).typography;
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
                style: typography.textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.onBackground,
                ),
              ),
              Text(
                '$percentage%',
                style: typography.textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.onBackground,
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
                      color: colors.onSurface.withValues(alpha: 0.1),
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
