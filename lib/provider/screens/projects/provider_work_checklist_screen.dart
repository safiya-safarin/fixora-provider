import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/provider_demo_mode.dart';
import '../../models/provider_demo_models.dart';
import '../../repositories/provider_demo_repository.dart';

/// Provider Work Checklist Screen
/// Displays the active project checklist items and safety milestones.
/// In Demo Mode ([ProviderDemoMode.isEnabled] == true), displays interactive
/// task items with checkboxes that preserve completion state during the session.
/// When Demo Mode is disabled, displays live backend checklist data or a clean status notice.
class ProviderWorkChecklistScreen extends StatefulWidget {
  final String projectId;
  final String? projectTitle;
  final List<ProviderDemoChecklistItem>? initialItems;

  const ProviderWorkChecklistScreen({
    super.key,
    required this.projectId,
    this.projectTitle,
    this.initialItems,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _tealLight = Color(0xFFE6F7F5);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _backgroundColor = Color(0xFFF8FAFC);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _textGrey = Color(0xFF64748B);

  @override
  State<ProviderWorkChecklistScreen> createState() =>
      _ProviderWorkChecklistScreenState();
}

class _ProviderWorkChecklistScreenState
    extends State<ProviderWorkChecklistScreen> {
  late List<ProviderDemoChecklistItem> _items;

  @override
  void initState() {
    super.initState();
    if (widget.initialItems != null) {
      _items = List.from(widget.initialItems!);
    } else if (ProviderDemoMode.isEnabled) {
      _items = ProviderDemoRepository.getChecklist(widget.projectId);
    } else {
      _items = [];
    }
  }

  void _toggleItem(String itemId) {
    if (ProviderDemoMode.isEnabled) {
      ProviderDemoRepository.toggleChecklistItem(widget.projectId, itemId);
      setState(() {
        _items = ProviderDemoRepository.getChecklist(widget.projectId);
      });
    } else {
      final idx = _items.indexWhere((i) => i.id == itemId);
      if (idx != -1) {
        setState(() {
          _items[idx] = _items[idx].copyWith(
            isCompleted: !_items[idx].isCompleted,
            completedAt: !_items[idx].isCompleted ? DateTime.now() : null,
          );
        });
      }
    }
  }

  int get _completedCount => _items.where((i) => i.isCompleted).length;
  double get _progressRatio =>
      _items.isEmpty ? 0.0 : (_completedCount / _items.length);

  @override
  Widget build(BuildContext context) {
    final showDemoChecklist = ProviderDemoMode.isEnabled && _items.isNotEmpty;

    return Scaffold(
      backgroundColor: ProviderWorkChecklistScreen._backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Project Reference Card
                    _buildProjectReferenceCard(),
                    const SizedBox(height: 16),

                    if (showDemoChecklist) ...[
                      // Interactive Checklist Progress Card
                      _buildChecklistProgressCard(),
                      const SizedBox(height: 16),

                      // Checklist items
                      _buildChecklistItemsList(),
                      const SizedBox(height: 20),
                    ],

                    // Checklist Status Notice (reporting pending backend API synchronization)
                    _buildPendingNoticeCard(),
                    const SizedBox(height: 20),

                    // Informational guidelines
                    _buildGuidelineCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          InkWell(
            key: const Key('provider_btn_back_checklist'),
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                    color: ProviderWorkChecklistScreen._borderColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 15,
                color: ProviderWorkChecklistScreen._darkNavy,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Work Checklist',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: ProviderWorkChecklistScreen._darkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectReferenceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ASSIGNED PROJECT',
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: ProviderWorkChecklistScreen._tealColor,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: ProviderWorkChecklistScreen._tealLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  widget.projectId,
                  key: const Key('provider_text_checklist_project_id'),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ProviderWorkChecklistScreen._tealColor,
                  ),
                ),
              ),
            ],
          ),
          if (widget.projectTitle != null &&
              widget.projectTitle!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              widget.projectTitle!,
              key: const Key('provider_text_checklist_project_title'),
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ProviderWorkChecklistScreen._darkNavy,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChecklistProgressCard() {
    final percent = (_progressRatio * 100).round();

    return Container(
      key: const Key('provider_checklist_progress_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Execution Milestones',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ProviderWorkChecklistScreen._darkNavy,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: percent == 100
                      ? const Color(0xFFDCFCE7)
                      : ProviderWorkChecklistScreen._tealLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$_completedCount of ${_items.length} ($percent%)',
                  key: const Key('provider_checklist_progress_text'),
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: percent == 100
                        ? const Color(0xFF15803D)
                        : ProviderWorkChecklistScreen._tealColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _progressRatio,
              minHeight: 8,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                ProviderWorkChecklistScreen._tealColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItemsList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = _items[index];
        return _buildChecklistItemTile(item);
      },
    );
  }

  Widget _buildChecklistItemTile(ProviderDemoChecklistItem item) {
    return InkWell(
      key: Key('provider_checklist_item_${item.id}'),
      onTap: () => _toggleItem(item.id),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: item.isCompleted ? const Color(0xFFF8FAFC) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: item.isCompleted
                ? const Color(0xFFE2E8F0)
                : const Color(0xFFF1F5F9),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Checkbox Icon
            Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: item.isCompleted
                    ? ProviderWorkChecklistScreen._tealColor
                    : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: item.isCompleted
                      ? ProviderWorkChecklistScreen._tealColor
                      : const Color(0xFFCBD5E1),
                  width: 1.5,
                ),
              ),
              child: item.isCompleted
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            // Title & Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.category.toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF64748B),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.title,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: item.isCompleted
                                ? const Color(0xFF64748B)
                                : ProviderWorkChecklistScreen._darkNavy,
                            decoration: item.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingNoticeCard() {
    return Container(
      key: const Key('provider_checklist_pending_notice'),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: ProviderWorkChecklistScreen._tealLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.checklist_rtl_rounded,
              color: ProviderWorkChecklistScreen._tealColor,
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Checklist Setup Pending',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: ProviderWorkChecklistScreen._darkNavy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Work checklist items and safety milestones have not yet been published for this project. They will appear here once the work order is activated by the client.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: ProviderWorkChecklistScreen._textGrey,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: ProviderWorkChecklistScreen._borderColor),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Backend API dependency: /api/provider/projects/${widget.projectId}/checklist is awaiting deployment.',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuidelineCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_outlined,
            size: 18,
            color: Color(0xFF16A34A),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Before starting on site, remember to bring appropriate PPE and verify access permissions with building management.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF15803D),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
