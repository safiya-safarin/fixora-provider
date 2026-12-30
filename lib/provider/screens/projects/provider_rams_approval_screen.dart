import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/provider_project_model.dart';
import '../../repositories/provider_project_repository.dart';
import '../../widgets/amazon_promo_banner.dart';
import 'provider_start_job_screen.dart';

class ProviderRamsApprovalScreen extends StatefulWidget {
  final String projectId;
  final ProviderProjectModel project;
  final IProviderProjectRepository repository;

  const ProviderRamsApprovalScreen({
    super.key,
    required this.projectId,
    required this.project,
    required this.repository,
  });

  @override
  State<ProviderRamsApprovalScreen> createState() =>
      _ProviderRamsApprovalScreenState();
}

class _ProviderRamsApprovalScreenState
    extends State<ProviderRamsApprovalScreen> {
  static const _teal = Color(0xFF0F766E);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _border = Color(0xFFE9E6DF);

  bool _readRams = true;
  bool _ppeReady = true;

  Future<void> _submitRams() async {
    final updated = await Navigator.of(context).push<ProviderProjectModel>(
      MaterialPageRoute(
        builder: (_) => ProviderStartJobScreen(
          projectId: widget.projectId,
          preloadedProject: widget.project,
          repository: widget.repository,
        ),
      ),
    );
    if (updated != null && mounted) {
      Navigator.of(context).pop(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          key: const Key('provider_rams_back'),
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
        ),
        title: Text(
          'Start Job',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: _ink,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F7F2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '• HSE / CDM',
              style: GoogleFonts.poppins(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: _teal,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildProjectCard(),
              const SizedBox(height: 12),
              _buildRamsDocuments(),
              const SizedBox(height: 12),
              _buildWorkerSignOff(),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E8),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFF7D88A)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 13,
                      color: Color(0xFFB7791F),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Locked until MasonBees Safety Desk approves • Avg < 2 min',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF9A6700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const AmazonPromoBanner(),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  key: const Key('provider_rams_submit_button'),
                  onPressed: _readRams && _ppeReady ? _submitRams : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _teal,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _teal.withValues(alpha: 0.45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    'Submit RAMS & Request Start',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Center(
                child: TextButton(
                  key: const Key('provider_rams_back_to_project'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Back to Project',
                    style: GoogleFonts.poppins(
                      color: _teal,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  Widget _buildProjectCard() {
    return _card(
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F7F2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.apartment_rounded, color: _teal, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.project.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${widget.project.clientName} • ${widget.project.siteLocation}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(color: _muted, fontSize: 10),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.project.formattedScheduledDateTimeLong,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(color: _muted, fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRamsDocuments() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('RAMS DOCUMENTS', trailing: '3 Required'),
          const SizedBox(height: 8),
          _documentRow('RA-2026 Hazard Assessment'),
          const Divider(height: 16),
          _documentRow('MS-2026 Method Statement'),
          const Divider(height: 16),
          _documentRow('Site Briefing & Fire Evacuation'),
        ],
      ),
    );
  }

  Widget _documentRow(String title) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFFFFEEF0),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.picture_as_pdf_rounded,
            color: Color(0xFFEF476F),
            size: 14,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              color: _ink,
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextButton(
          onPressed: () {},
          style: TextButton.styleFrom(
            foregroundColor: _teal,
            minimumSize: Size.zero,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Read',
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkerSignOff() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('WORKER SIGN-OFF'),
          const SizedBox(height: 6),
          _signOffCheckbox(
            title: 'UK RAMS & COSHH controls',
            value: _readRams,
            onChanged: (value) => setState(() => _readRams = value),
          ),
          _signOffCheckbox(
            title: 'Health & Safety Act 1974 compliance',
            value: _ppeReady,
            onChanged: (value) => setState(() => _ppeReady = value),
          ),
          const Divider(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'David M. Miller  •  Signed & GPS Verified',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: _muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.verified_rounded, color: _teal, size: 14),
            ],
          ),
        ],
      ),
    );
  }

  Widget _signOffCheckbox({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: Checkbox(
                value: value,
                onChanged: (checked) => onChanged(checked ?? false),
                activeColor: _teal,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  color: _ink,
                  fontSize: 9.5,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, {String? trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            color: _muted,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: GoogleFonts.poppins(
              color: _teal,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}
