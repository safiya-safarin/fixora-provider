import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../widgets/verification_progress_indicator.dart';
import '../../../../widgets/verification_step_header.dart';

/// Placeholder screen for Step 6 of the 8-step Provider Document Verification workflow:
/// Environmental & Quality Management.
/// Displays progress at 6/8 and awaits future implementation of Step 6 without faking completion.
class ProviderVerificationStep6Placeholder extends StatelessWidget {
  const ProviderVerificationStep6Placeholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F3),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VerificationStepHeader(
                currentStep: 6,
                totalSteps: 8,
                title: 'Environmental & Quality',
                subtitle:
                    'Provide your environmental policies, waste management, and quality assurance.',
                onBack: () => Navigator.of(context).pop(),
                showStepPill: true,
                showStepTextBelowTitle: false,
              ),
              const SizedBox(height: 16),
              const VerificationProgressIndicator(currentStep: 6, totalSteps: 8),
              const SizedBox(height: 40),
              Expanded(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F7F5),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.eco_outlined,
                            color: Color(0xFF0F766E),
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Step 6: Environmental & Quality',
                          key: const Key('provider_step6_placeholder_title'),
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Step 6 of the 8-step verification process will be available here.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF64748B),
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
    );
  }
}

