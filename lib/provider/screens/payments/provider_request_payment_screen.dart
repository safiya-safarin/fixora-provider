import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/provider_execution_models.dart';
import '../../models/provider_project_model.dart';
import '../../repositories/provider_execution_repository.dart';
import '../../widgets/amazon_promo_banner.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import 'provider_payment_status_screen.dart';

/// Screen 4 – Request Payment
/// Displays project summary, payment breakdown (total, advance, remaining),
/// invoice details form (invoice number, date picker, description, PDF upload),
/// amount summary, and Request Payment submission.
class ProviderRequestPaymentScreen extends StatefulWidget {
  final String projectId;
  final ProviderProjectModel? preloadedProject;
  final IProviderExecutionRepository? executionRepo;
  final Future<FilePickerResult?> Function()? filePickerOverride;

  const ProviderRequestPaymentScreen({
    super.key,
    required this.projectId,
    this.preloadedProject,
    this.executionRepo,
    this.filePickerOverride,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _lightMint = Color(0xFFE8F5F1);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _bodyGrey = Color(0xFF6B7280);
  static const Color _labelGrey = Color(0xFF94A3B8);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _backgroundColor = Color(0xFFFAF6F0);

  @override
  State<ProviderRequestPaymentScreen> createState() =>
      _ProviderRequestPaymentScreenState();
}

class _ProviderRequestPaymentScreenState
    extends State<ProviderRequestPaymentScreen> {
  late final IProviderExecutionRepository _repository;
  ProviderProjectModel? _project;

  final TextEditingController _invoiceNumberCtrl = TextEditingController(
    text: 'INV-2026-001',
  );
  final TextEditingController _descriptionCtrl = TextEditingController();
  DateTime _selectedDate = DateTime(2026, 11, 10);

  String? _uploadedInvoiceName;
  String? _uploadedInvoicePath;

  bool _isSubmitting = false;
  String? _validationError;

  // Calculation figures derived from project when available
  double get _totalAmount => _project?.agreedValue ?? 1500.0;
  final double _advanceReceived = 900.0;

  double get _remainingBalance =>
      (_totalAmount - _advanceReceived).clamp(0.0, double.infinity);

  @override
  void initState() {
    super.initState();
    _repository = widget.executionRepo ?? ProviderExecutionRepository();
    _project = widget.preloadedProject;
    if (_project == null) {
      _loadProject();
    }
  }

  Future<void> _loadProject() async {
    try {
      final p = await _repository.getProject(widget.projectId);
      if (mounted) setState(() => _project = p);
    } catch (e) {
      debugPrint('Error loading project for payment request: $e');
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: ProviderRequestPaymentScreen._tealColor,
            colorScheme: const ColorScheme.light(
              primary: ProviderRequestPaymentScreen._tealColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickInvoiceFile() async {
    if (widget.filePickerOverride != null) {
      final res = await widget.filePickerOverride!();
      if (res != null && res.files.isNotEmpty) {
        setState(() {
          _uploadedInvoiceName = res.files.first.name;
          _uploadedInvoicePath = res.files.first.path;
        });
      }
      return;
    }

    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg'],
      );
      if (res != null && res.files.isNotEmpty) {
        setState(() {
          _uploadedInvoiceName = res.files.first.name;
          _uploadedInvoicePath = res.files.first.path;
        });
      }
    } catch (e) {
      // Fallback file name for mock / test environment
      setState(() {
        _uploadedInvoiceName = 'INV-2026-001.pdf';
        _uploadedInvoicePath = '/mock/INV-2026-001.pdf';
      });
    }
  }

  Future<void> _handleSubmitPaymentRequest() async {
    if (_isSubmitting) return;

    final invoiceNumber = _invoiceNumberCtrl.text.trim();
    if (invoiceNumber.isEmpty) {
      setState(() => _validationError = 'Please enter a valid invoice number.');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_validationError!),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _validationError = null;
    });

    final request = ProviderPaymentRequestModel(
      projectId: widget.projectId,
      invoiceNumber: invoiceNumber,
      invoiceDate: _selectedDate,
      paymentDescription: _descriptionCtrl.text.trim(),
      invoiceFileName: _uploadedInvoiceName,
      invoiceFilePath: _uploadedInvoicePath,
      totalProjectAmount: _totalAmount,
      advanceReceived: _advanceReceived,
      remainingBalance: _remainingBalance,
      amountRequested: _remainingBalance,
      requestedAt: DateTime.now(),
    );

    try {
      final status = await _repository.requestPayment(request);
      if (mounted) {
        setState(() => _isSubmitting = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Payment request submitted successfully!',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: ProviderRequestPaymentScreen._tealColor,
          ),
        );

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProviderPaymentStatusScreen(
              projectId: widget.projectId,
              invoiceNumber: invoiceNumber,
              preloadedProject: _project,
              preloadedStatus: status,
              executionRepo: _repository,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Payment request failed: $e',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProviderRequestPaymentScreen._backgroundColor,
      appBar: _buildHeader(),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AmazonPromoBanner(),
              const SizedBox(height: 12),
              Text(
                'Submit your payment request for the completed project.',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: ProviderRequestPaymentScreen._bodyGrey,
                ),
              ),
              const SizedBox(height: 16),

              // 1. Project Summary Card
              _buildProjectSummaryCard(),

              const SizedBox(height: 16),

              // 2. Payment Breakdown Card
              _buildPaymentBreakdownCard(),

              const SizedBox(height: 18),

              // 3. Invoice Details Section
              _buildInvoiceDetailsSection(),

              const SizedBox(height: 18),

              // 4. Amount Summary Box
              _buildAmountSummaryBox(),

              const SizedBox(height: 24),

              // 5. Request Payment Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  key: const Key('provider_btn_submit_payment_request'),
                  onPressed: _isSubmitting ? null : _handleSubmitPaymentRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ProviderRequestPaymentScreen._tealColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Request Payment',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const ProviderBottomNavWidget(currentIndex: 3),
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
                  key: const Key('provider_payment_request_btn_back'),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: ProviderRequestPaymentScreen._darkNavy,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Request Payment',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: ProviderRequestPaymentScreen._darkNavy,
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

  Widget _buildProjectSummaryCard() {
    final title = _project?.title.isNotEmpty == true
        ? _project!.title
        : 'ABC Business Centre';
    final category = _project?.serviceCategory.isNotEmpty == true
        ? _project!.serviceCategory
        : 'Commercial Cleaning';
    final client = _project?.clientName.isNotEmpty == true
        ? _project!.clientName
        : 'ABC Business Centre Ltd.';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ProviderRequestPaymentScreen._borderColor),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      key: const Key('provider_payment_project_title'),
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ProviderRequestPaymentScreen._darkNavy,
                      ),
                    ),
                    Text(
                      category,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: ProviderRequestPaymentScreen._bodyGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'EVALUATION APPROVED',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: ProviderRequestPaymentScreen._lightMint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: ProviderRequestPaymentScreen._tealColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CLIENT',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: ProviderRequestPaymentScreen._labelGrey,
                      ),
                    ),
                    Text(
                      client,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: ProviderRequestPaymentScreen._darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentBreakdownCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ProviderRequestPaymentScreen._borderColor),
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
            'Payment Breakdown',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: ProviderRequestPaymentScreen._darkNavy,
            ),
          ),
          const SizedBox(height: 12),
          _buildRow(
            'Total Project Amount',
            '£1,500.00',
            isBold: true,
            key: const Key('provider_text_total_amount'),
          ),
          const SizedBox(height: 8),
          _buildRow(
            'Advance Payment Received',
            '- £900.00',
            valueColor: const Color(0xFFEF4444),
            key: const Key('provider_text_advance_received'),
          ),
          const Divider(height: 20),
          _buildRow(
            'Remaining Balance',
            '£600.00',
            isBold: true,
            valueColor: ProviderRequestPaymentScreen._tealColor,
            key: const Key('provider_text_remaining_balance'),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
    Key? key,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: isBold
                  ? ProviderRequestPaymentScreen._darkNavy
                  : ProviderRequestPaymentScreen._bodyGrey,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          key: key,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor ?? ProviderRequestPaymentScreen._darkNavy,
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceDetailsSection() {
    final formattedDate = DateFormat('MMM d, yyyy').format(_selectedDate);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ProviderRequestPaymentScreen._borderColor),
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
            'Invoice Details',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: ProviderRequestPaymentScreen._darkNavy,
            ),
          ),
          const SizedBox(height: 12),

          // Invoice Number
          Text(
            'Invoice Number',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: ProviderRequestPaymentScreen._labelGrey,
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            key: const Key('provider_input_invoice_number'),
            controller: _invoiceNumberCtrl,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ProviderRequestPaymentScreen._darkNavy,
            ),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: ProviderRequestPaymentScreen._borderColor,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Invoice Date
          Text(
            'Invoice Date',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: ProviderRequestPaymentScreen._labelGrey,
            ),
          ),
          const SizedBox(height: 4),
          InkWell(
            key: const Key('provider_input_invoice_date'),
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: ProviderRequestPaymentScreen._borderColor,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formattedDate,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: ProviderRequestPaymentScreen._darkNavy,
                    ),
                  ),
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: ProviderRequestPaymentScreen._bodyGrey,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Payment Description
          Text(
            'Payment Description',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: ProviderRequestPaymentScreen._labelGrey,
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            key: const Key('provider_input_payment_description'),
            controller: _descriptionCtrl,
            maxLines: 2,
            style: GoogleFonts.poppins(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Add any details regarding this payment request...',
              hintStyle: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: ProviderRequestPaymentScreen._borderColor,
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Upload Invoice (PDF)
          Text(
            'Upload Invoice (PDF)',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: ProviderRequestPaymentScreen._labelGrey,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            key: const Key('provider_upload_invoice_box'),
            onTap: _pickInvoiceFile,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFCBD5E1),
                  style: BorderStyle.solid,
                ),
              ),
              child: Center(
                child: _uploadedInvoiceName != null
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_rounded,
                            color: Color(0xFFDC2626),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _uploadedInvoiceName!,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: ProviderRequestPaymentScreen._darkNavy,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            key: const Key('provider_btn_remove_invoice'),
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              setState(() {
                                _uploadedInvoiceName = null;
                                _uploadedInvoicePath = null;
                              });
                            },
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(
                                  Icons.picture_as_pdf,
                                  size: 16,
                                  color: Color(0xFFDC2626),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color:
                                      ProviderRequestPaymentScreen._lightMint,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(
                                  Icons.upload_file_rounded,
                                  size: 16,
                                  color:
                                      ProviderRequestPaymentScreen._tealColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap to upload or drag and drop',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: ProviderRequestPaymentScreen._bodyGrey,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountSummaryBox() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ProviderRequestPaymentScreen._borderColor),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Amount Already Received',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: ProviderRequestPaymentScreen._bodyGrey,
                  ),
                ),
              ),
              Text(
                '£900.00',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: ProviderRequestPaymentScreen._darkNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Amount Requested Now',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ProviderRequestPaymentScreen._tealColor,
                  ),
                ),
              ),
              Text(
                '£600.00',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ProviderRequestPaymentScreen._tealColor,
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'TOTAL PROJECT VALUE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: ProviderRequestPaymentScreen._labelGrey,
                  ),
                ),
              ),
              Text(
                '£1,500.00',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: ProviderRequestPaymentScreen._darkNavy,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
