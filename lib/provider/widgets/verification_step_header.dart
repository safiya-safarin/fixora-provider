import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Reusable header for all 8 verification steps in the Provider Document Verification workflow.
class VerificationStepHeader extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final Widget? trailing;
  final bool showStepPill;
  final bool showStepTextBelowTitle;

  const VerificationStepHeader({
    super.key,
    required this.currentStep,
    this.totalSteps = 8,
    required this.title,
    required this.subtitle,
    required this.onBack,
    this.trailing,
    this.showStepPill = false,
    this.showStepTextBelowTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Row: Back button and optional trailing badge/pill
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                key: const Key('provider_verification_back_button'),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Color(0xFF0F172A),
                  size: 20,
                ),
                padding: EdgeInsets.zero,
                onPressed: onBack,
              ),
            ),
            if (showStepPill)
              Container(
                key: const Key('provider_verification_step_badge'),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'STEP $currentStep OF $totalSteps',
                  key: const Key('provider_verification_step_text'),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F766E),
                    letterSpacing: 0.5,
                  ),
                ),
              )
            else
              ?trailing,
          ],
        ),
        const SizedBox(height: 14),

        // Title
        Text(
          title,
          key: const Key('provider_verification_title'),
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),

        // Optional Step Indicator Text below title
        if (showStepTextBelowTitle) ...[
          const SizedBox(height: 2),
          Text(
            'Step $currentStep of $totalSteps',
            key: const Key('provider_verification_step_text'),
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
        ],

        const SizedBox(height: 8),

        // Subtitle
        Text(
          subtitle,
          key: const Key('provider_verification_subtitle'),
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF64748B),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
