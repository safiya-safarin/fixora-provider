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
    final isActive =
        project.status == ProviderProjectStatus.inProgress ||
        project.status == ProviderProjectStatus.onHold;
    final isCompleted = project.status == ProviderProjectStatus.completed;

    String dateDisplay = '';
    if (isUpcoming && project.scheduledDateTime != null) {
      dateDisplay = project.formattedScheduledDateTime.replaceFirst(
        ' - ',
        ' • ',
      );
    } else if (isCompleted && project.completionDate != null) {
      dateDisplay = 'Completed on ${project.formattedCompletionDate}';
    } else if (isActive && project.startDate != null) {
      dateDisplay = 'Due: ${project.formattedStartDate}';
    }
    final cardColor = isActive
        ? const Color(0xFFF1FAF7)
        : isCompleted
        ? const Color(0xFFFAF8FE)
        : Colors.white;
    final cardBorderColor = isActive
        ? const Color(0xFFDCEFE8)
        : isCompleted
        ? const Color(0xFFEDE7F7)
        : const Color(0xFFF1EEE8);

    return Container(
      key: Key('provider_project_card_${project.id}'),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.025),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                const SizedBox(height: 10),

                Text(
                  project.title,
                  key: Key('provider_project_title_${project.id}'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _darkNavy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${project.clientName} • ${project.siteLocation}',
                  key: Key('provider_project_client_${project.id}'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: _textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (dateDisplay.isNotEmpty) ...[
                  const SizedBox(height: 9),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.78),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: cardBorderColor),
                    ),
                    child: Text(
                      dateDisplay,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: _textGrey,
                      ),
                    ),
                  ),
                ],

                if (isActive && project.progressPercentage != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Work Progress',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _textGrey,
                          ),
                        ),
                      ),
                      Text(
                        '${project.progressPercentage}%',
                        key: Key(
                          'provider_project_progress_text_${project.id}',
                        ),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _darkNavy,
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: onTap,
                        style: TextButton.styleFrom(
                          foregroundColor: _tealColor,
                          backgroundColor: const Color(0xFFE4F4EF),
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          'Update',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      key: Key('provider_project_progress_bar_${project.id}'),
                      value: (project.progressPercentage! / 100).clamp(
                        0.0,
                        1.0,
                      ),
                      minHeight: 5,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        _tealColor,
                      ),
                    ),
                  ),
                ],

                if (isUpcoming && onStartJob != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      key: Key('provider_btn_start_job_${project.id}'),
                      onPressed: isStartingJob
                          ? null
                          : () => onStartJob!(project),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _tealColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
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
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                Text(
                                  'Start Job',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFECE8E2)),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SERVICE',
                            style: GoogleFonts.poppins(
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: _labelGrey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            project.serviceCategory,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _darkNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'TEAM',
                          style: GoogleFonts.poppins(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: _labelGrey,
                          ),
                        ),
                        const SizedBox(width: 7),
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

    final initials =
        project.assignedTeamName != null && project.assignedTeamName!.isNotEmpty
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
