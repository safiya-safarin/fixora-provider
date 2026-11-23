import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/provider_project_model.dart';
import 'provider_project_status_badge.dart';

/// Reusable project card widget matching the cards across all 4 tabs
class ProviderProjectCard extends StatelessWidget {
  final ProviderProjectModel project;
  final VoidCallback onTap;
  final ValueChanged<ProviderProjectModel>? onStartJob;
  final bool isStartingJob;

  const ProviderProjectCard({
    super.key,
    required this.project,
    required this.onTap,
    this.onStartJob,
    this.isStartingJob = false,
  });

  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _textGrey = Color(0xFF64748B);
  static const Color _labelGrey = Color(0xFF94A3B8);

  @override
  Widget build(BuildContext context) {
    final isUpcoming = project.status == ProviderProjectStatus.upcoming;
    final isActive = project.status == ProviderProjectStatus.inProgress ||
        project.status == ProviderProjectStatus.onHold;
    final isCompleted = project.status == ProviderProjectStatus.completed;

    String dateDisplay = '';
    if (isUpcoming && project.scheduledDateTime != null) {
      dateDisplay = project.formattedScheduledDateTime;
    } else if (isCompleted && project.completionDate != null) {
      dateDisplay = project.formattedCompletionDate;
    } else if (project.startDate != null) {
      dateDisplay = project.formattedStartDate;
    }

    return Container(
      key: Key('provider_project_card_${project.id}'),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Status Badge(s) + Chevron Right
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ProviderProjectStatusBadge(
                      status: project.status,
                      paymentStatus: project.paymentStatus,
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFFCBD5E1),
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Title: Project Name
                Text(
                  project.title,
                  key: Key('provider_project_title_${project.id}'),
                  style: GoogleFonts.poppins(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: _darkNavy,
                  ),
                ),
                const SizedBox(height: 3),

                // Client Name
                Text(
                  project.clientName,
                  key: Key('provider_project_client_${project.id}'),
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: _labelGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),

                // Location + Date row
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: _labelGrey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      project.siteLocation,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: _textGrey,
                      ),
                    ),
                    if (dateDisplay.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: _labelGrey,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          dateDisplay,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: _textGrey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),

                // Progress Bar (if active and progress is available)
                if (isActive && project.progressPercentage != null) ...[
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'WORK PROGRESS',
                        style: GoogleFonts.poppins(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: _labelGrey,
                        ),
                      ),
                      Text(
                        '${project.progressPercentage}%',
                        key: Key('provider_project_progress_text_${project.id}'),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _darkNavy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      key: Key('provider_project_progress_bar_${project.id}'),
                      value: (project.progressPercentage! / 100).clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: const AlwaysStoppedAnimation<Color>(_tealColor),
                    ),
                  ),
                ],

                // Start Job button (if upcoming)
                if (isUpcoming && onStartJob != null) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      key: Key('provider_btn_start_job_${project.id}'),
                      onPressed: isStartingJob ? null : () => onStartJob!(project),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _tealColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: isStartingJob
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Start Job',
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],

                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),

                // Bottom Row: SERVICE & TEAM
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Service Info
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SERVICE',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: _labelGrey,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          project.serviceCategory,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _darkNavy,
                          ),
                        ),
                      ],
                    ),

                    // Team Avatar / Indicator
                    Row(
                      children: [
                        Text(
                          'TEAM',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: _labelGrey,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _buildTeamAvatar(project),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTeamAvatar(ProviderProjectModel project) {
    if (project.assignedTeamAvatar != null &&
        project.assignedTeamAvatar!.isNotEmpty) {
      return CircleAvatar(
        radius: 13,
        backgroundImage: NetworkImage(project.assignedTeamAvatar!),
      );
    }

    final initials = project.assignedTeamName != null &&
            project.assignedTeamName!.isNotEmpty
        ? project.assignedTeamName!.trim()[0].toUpperCase()
        : 'T';

    return CircleAvatar(
      radius: 13,
      backgroundColor: const Color(0xFFE6F7F5),
      child: Text(
        initials,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: _tealColor,
        ),
      ),
    );
  }
}

