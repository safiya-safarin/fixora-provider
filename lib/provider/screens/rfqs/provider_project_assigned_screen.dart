import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../home/provider_home_screen.dart';
import '../projects/provider_project_details_screen.dart';
import '../../models/provider_rfq_models.dart';
import '../../repositories/provider_rfq_repository.dart';

/// Screen 4: Provider Project Assigned Success Screen (Screenshot 3 Right Side)
/// Displayed ONLY after successful backend assignment confirmation.
/// Shows project summary, notification notice, View Project, and Back to Dashboard.
class ProviderProjectAssignedScreen extends StatelessWidget {
  final ProviderAssignedProjectModel assignedProject;
  final IProviderRfqRepository? repository;

  const ProviderProjectAssignedScreen({
    super.key,
    required this.assignedProject,
    this.repository,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _backgroundColor = Color(0xFFF8FAFC);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _textGrey = Color(0xFF64748B);

  void _navigateToProject(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderProjectDetailsScreen(
          projectId: assignedProject.projectId,
        ),
      ),
    );
  }

  void _navigateToDashboard(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ProviderHomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // Top Row: Back Arrow
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    key: const Key('provider_project_assigned_back_button'),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: _darkNavy,
                      size: 24,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        _navigateToDashboard(context);
                      }
                    },
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 12),

                      // Success Checkmark Icon Badge
                      _buildSuccessBadge(),
                      const SizedBox(height: 18),

                      // Title & Subtitle
                      Text(
                        'Project Assigned',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _darkNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'This project has been officially added\nto your schedule.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: _textGrey,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Project Summary Card
                      _buildProjectSummaryCard(),
                      const SizedBox(height: 20),

                      // Information Notice
                      _buildInformationNotice(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Bottom Actions: View Project & Back to Dashboard
              _buildBottomButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessBadge() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: const Color(0xFFD1FAE5),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            color: Color(0xFF10B981),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 32,
          ),
        ),
      ),
    );
  }

  Widget _buildProjectSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project Name
          _buildItemLabel('PROJECT NAME'),
          const SizedBox(height: 2),
          Text(
            assignedProject.projectName,
            key: const Key('provider_assigned_project_name'),
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _darkNavy,
            ),
          ),
          const SizedBox(height: 16),

          // Client
          _buildItemLabel('CLIENT'),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  size: 14,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                assignedProject.clientName,
                key: const Key('provider_assigned_client_name'),
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _darkNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Start Date & Completion
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildItemLabel('START DATE'),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: _tealColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          assignedProject.startDate,
                          key: const Key('provider_assigned_start_date'),
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _darkNavy,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildItemLabel('COMPLETION'),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: _tealColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          assignedProject.completionDate,
                          key: const Key('provider_assigned_completion_date'),
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _darkNavy,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Assigned Team
          _buildItemLabel('ASSIGNED TEAM'),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F7F5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.group_rounded,
                  size: 14,
                  color: _tealColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  assignedProject.assignedTeam,
                  key: const Key('provider_assigned_team_name'),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _darkNavy,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: const Color(0xFF94A3B8),
      ),
    );
  }

  Widget _buildInformationNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.info_rounded,
              size: 16,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Notifications have been sent to the assigned team members. You can manage project milestones in the dashboard.',
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                color: _textGrey,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            key: const Key('provider_btn_view_assigned_project'),
            onPressed: () => _navigateToProject(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: _tealColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'View Project',
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          key: const Key('provider_btn_back_to_dashboard'),
          onPressed: () => _navigateToDashboard(context),
          style: TextButton.styleFrom(
            foregroundColor: _textGrey,
          ),
          child: Text(
            'Back to Dashboard',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _textGrey,
            ),
          ),
        ),
      ],
    );
  }
}
