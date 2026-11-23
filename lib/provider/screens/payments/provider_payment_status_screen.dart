import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../profile/provider_help_support_screen.dart';
import '../../models/provider_execution_models.dart';
import '../../models/provider_project_model.dart';
import '../../repositories/provider_execution_repository.dart';
import '../../widgets/provider_bottom_nav_widget.dart';

/// Screen 5 – Payment Status
/// Displays status summary, 5-stage processing timeline, payment summary box,
/// invoice download action, and Provider support action.
class ProviderPaymentStatusScreen extends StatefulWidget {
  final String projectId;
  final String? invoiceNumber;
  final ProviderProjectModel? preloadedProject;
  final ProviderPaymentStatusModel? preloadedStatus;
  final IProviderExecutionRepository? executionRepo;

  const ProviderPaymentStatusScreen({
    super.key,
    required this.projectId,
    this.invoiceNumber,
    this.preloadedProject,
    this.preloadedStatus,
    this.executionRepo,
  });

  static const Color _tealColor = Color(0xFF0D6B5C);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _bodyGrey = Color(0xFF6B7280);
  static const Color _labelGrey = Color(0xFF94A3B8);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _backgroundColor = Color(0xFFF8F9FA);

  @override
  State<ProviderPaymentStatusScreen> createState() =>
      _ProviderPaymentStatusScreenState();
}

class _ProviderPaymentStatusScreenState
    extends State<ProviderPaymentStatusScreen> {
  late final IProviderExecutionRepository _repository;
  ProviderPaymentStatusModel? _status;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _repository = widget.executionRepo ?? ProviderExecutionRepository();
    _status = widget.preloadedStatus;
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    if (_status != null) {
      setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final fetched = await _repository.getPaymentStatus(widget.projectId);
      if (mounted) {
        setState(() {
          _status = fetched;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading payment status: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _downloadInvoice() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Downloading invoice ${widget.invoiceNumber ?? _status?.invoiceNumber ?? "INV-2026-001"}...',
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: ProviderPaymentStatusScreen._tealColor,
      ),
    );
  }

  void _openSupport() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ProviderHelpSupportScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProviderPaymentStatusScreen._backgroundColor,
      appBar: _buildHeader(),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: ProviderPaymentStatusScreen._tealColor,
                ),
              )
            : _buildContent(),
      ),
      bottomNavigationBar:
          const ProviderBottomNavWidget(currentIndex: 0),
    );
  }

  PreferredSizeWidget _buildHeader() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(66),
      child: Container(
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  key: const Key('provider_payment_status_btn_back'),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: ProviderPaymentStatusScreen._darkNavy,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Payment Status',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: ProviderPaymentStatusScreen._darkNavy,
                        ),
                      ),
                      Text(
                        'Track your project payment',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: ProviderPaymentStatusScreen._bodyGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Status Summary Card
          _buildStatusSummaryCard(),

          const SizedBox(height: 16),

          // 2. Processing Timeline Card
          _buildProcessingTimelineCard(),

          const SizedBox(height: 16),

          // 3. Payment Summary Box
          _buildPaymentSummaryBox(),

          const SizedBox(height: 20),

          // 4. Bottom Action Buttons (Invoice + Support)
          Row(
            children: [
              // Invoice download
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    key: const Key('provider_btn_download_invoice'),
                    onPressed: _downloadInvoice,
                    icon: const Icon(
                      Icons.download_rounded,
                      size: 18,
                      color: ProviderPaymentStatusScreen._darkNavy,
                    ),
                    label: Text(
                      'Invoice',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderPaymentStatusScreen._darkNavy,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: ProviderPaymentStatusScreen._borderColor,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Support
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    key: const Key('provider_btn_payment_support'),
                    onPressed: _openSupport,
                    icon: const Icon(
                      Icons.headset_mic_outlined,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: Text(
                      'Support',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ProviderPaymentStatusScreen._tealColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildStatusSummaryCard() {
    final projectName = _status?.projectName.isNotEmpty == true
        ? _status!.projectName
        : 'ABC Business Centre';
    final invoiceNo = widget.invoiceNumber ??
        _status?.invoiceNumber ??
        'INV-2026-001';
    final amountReq = _status?.formattedAmountRequested ?? '£600.00';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProviderPaymentStatusScreen._borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'STATUS',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: ProviderPaymentStatusScreen._labelGrey,
                  letterSpacing: 0.8,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD97706),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Pending',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFB45309),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Payment Requested',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: ProviderPaymentStatusScreen._darkNavy,
            ),
          ),
          const SizedBox(height: 14),
          _buildInfoRow('Project', projectName,
              key: const Key('provider_status_project_name')),
          const SizedBox(height: 6),
          _buildInfoRow('Invoice Number', invoiceNo,
              key: const Key('provider_status_invoice_number')),
          const SizedBox(height: 6),
          _buildInfoRow('Request Date', 'Nov 10, 2026',
              key: const Key('provider_status_request_date')),
          const SizedBox(height: 6),
          _buildInfoRow('Amount Requested', amountReq,
              valueColor: ProviderPaymentStatusScreen._tealColor,
              isBold: true,
              key: const Key('provider_status_amount_requested')),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value,
      {Color? valueColor, bool isBold = false, Key? key}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            color: ProviderPaymentStatusScreen._bodyGrey,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          key: key,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: valueColor ?? ProviderPaymentStatusScreen._darkNavy,
          ),
        ),
      ],
    );
  }

  Widget _buildProcessingTimelineCard() {
    final stages = _status?.timeline ??
        [
          const ProviderTimelineStageModel(
            title: 'Work Completed',
            subtitle: 'Verified by Site Supervisor',
            stageStatus: 'completed',
          ),
          const ProviderTimelineStageModel(
            title: 'Evaluation Approved',
            subtitle: 'Quality check passed',
            stageStatus: 'completed',
          ),
          const ProviderTimelineStageModel(
            title: 'Payment Requested',
            subtitle: 'Invoice submitted for processing',
            stageStatus: 'completed',
          ),
          const ProviderTimelineStageModel(
            title: 'Payment Processing',
            subtitle: 'Awaiting Treasury department release',
            stageStatus: 'inProgress',
          ),
          const ProviderTimelineStageModel(
            title: 'Payment Received',
            subtitle: 'Funds credited to your account',
            stageStatus: 'pending',
          ),
        ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProviderPaymentStatusScreen._borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Processing Timeline',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: ProviderPaymentStatusScreen._darkNavy,
            ),
          ),
          const SizedBox(height: 16),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stages.length,
            itemBuilder: (ctx, idx) {
              final stage = stages[idx];
              final isLast = idx == stages.length - 1;
              return _buildTimelineItem(stage, isLast);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(ProviderTimelineStageModel stage, bool isLast) {
    Widget icon;
    if (stage.stageStatus == 'completed') {
      icon = Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: Color(0xFF10B981),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, size: 14, color: Colors.white),
      );
    } else if (stage.stageStatus == 'inProgress') {
      icon = Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: Color(0xFFFEF3C7),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Icon(
            Icons.hourglass_top_rounded,
            size: 13,
            color: Color(0xFFD97706),
          ),
        ),
      );
    } else {
      icon = Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFCBD5E1), width: 2),
        ),
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              icon,
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: const Color(0xFFE2E8F0),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        stage.title,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: ProviderPaymentStatusScreen._darkNavy,
                        ),
                      ),
                      if (stage.stageStatus == 'inProgress')
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'IN PROGRESS',
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFB45309),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stage.subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: ProviderPaymentStatusScreen._bodyGrey,
                    ),
                  ),
                  if (stage.formattedDate.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'COMPLETED • ${stage.formattedDate}',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: ProviderPaymentStatusScreen._labelGrey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummaryBox() {
    return Container(
      decoration: BoxDecoration(
        color: ProviderPaymentStatusScreen._tealColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ProviderPaymentStatusScreen._tealColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PAYMENT SUMMARY',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white70,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Project Amount',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
              Text(
                '£1,500.00',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Advance Received',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
              Text(
                '£900.00',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Divider(color: Colors.white.withOpacity(0.25), height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Remaining Payment',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    '£600.00',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
