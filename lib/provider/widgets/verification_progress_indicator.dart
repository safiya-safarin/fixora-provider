import 'package:flutter/material.dart';

/// Reusable 8-step progress bar for the Provider Document Verification workflow.
class VerificationProgressIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const VerificationProgressIndicator({
    super.key,
    required this.currentStep,
    this.totalSteps = 8,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (currentStep / totalSteps).clamp(0.0, 1.0);

    return Container(
      key: const Key('provider_verification_progress_indicator'),
      width: double.infinity,
      height: 5,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(4),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: constraints.maxWidth * progress,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFF0F766E), // Teal active progress
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        },
      ),
    );
  }
}

