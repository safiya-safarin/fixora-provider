import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/provider_project_model.dart';

/// Reusable status badge widget for Provider Projects
class ProviderProjectStatusBadge extends StatelessWidget {
  final ProviderProjectStatus status;
  final ProviderPaymentStatus paymentStatus;

  const ProviderProjectStatusBadge({
    super.key,
    required this.status,
    this.paymentStatus = ProviderPaymentStatus.none,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textColor;
    final label = status == ProviderProjectStatus.upcoming
        ? 'CONFIRMED'
        : status.displayName;

    switch (status) {
      case ProviderProjectStatus.inProgress:
        bg = const Color(0xFFE6F7F5);
        textColor = const Color(0xFF0F766E);
        break;
      case ProviderProjectStatus.onHold:
        bg = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        break;
      case ProviderProjectStatus.upcoming:
        bg = const Color(0xFFE7F7F1);
        textColor = const Color(0xFF0F766E);
        break;
      case ProviderProjectStatus.completed:
        bg = const Color(0xFFF1EBFA);
        textColor = const Color(0xFF7C3AED);
        break;
      case ProviderProjectStatus.cancelled:
        bg = const Color(0xFFFEE2E2);
        textColor = const Color(0xFFEF4444);
        break;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Primary Project Status
        Container(
          key: Key('provider_project_status_badge_${status.name}'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: textColor,
            ),
          ),
        ),

        // Optional Payment Status Badge (for completed projects)
        if (paymentStatus != ProviderPaymentStatus.none) ...[
          const SizedBox(width: 6),
          _buildPaymentBadge(),
        ],
      ],
    );
  }

  Widget _buildPaymentBadge() {
    final isPaid = paymentStatus == ProviderPaymentStatus.paid;
    final bg = isPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7);
    final textCol = isPaid ? const Color(0xFF16A34A) : const Color(0xFFD97706);

    return Container(
      key: Key('provider_payment_status_badge_${paymentStatus.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        paymentStatus.displayName,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: textCol,
        ),
      ),
    );
  }
}
