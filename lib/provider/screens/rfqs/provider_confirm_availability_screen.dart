import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/provider_rfq_models.dart';
import 'provider_project_assigned_screen.dart';
import '../../repositories/provider_rfq_repository.dart';

/// Screen 3: Provider Confirm Availability Screen (Screenshot 3 Left Side)
/// Allows setting start date, estimated completion, additional notes,
/// confirming availability, and sending confirmation to assign project.
class ProviderConfirmAvailabilityScreen extends StatefulWidget {
  final String rfqId;
  final ProviderRfqModel? rfqModel;
  final IProviderRfqRepository? repository;

  const ProviderConfirmAvailabilityScreen({
    super.key,
    required this.rfqId,
    this.rfqModel,
    this.repository,
  });

  @override
  State<ProviderConfirmAvailabilityScreen> createState() =>
      _ProviderConfirmAvailabilityScreenState();
}

class _ProviderConfirmAvailabilityScreenState
    extends State<ProviderConfirmAvailabilityScreen> {
  late final IProviderRfqRepository _repository;
  late ProviderRfqModel _rfq;

  DateTime? _selectedStartDate;
  String _estimatedCompletion = '5 Days';
  final TextEditingController _notesController = TextEditingController();
  bool _isAvailableConfirmed = true;

  bool _isSubmitting = false;
  String? _dateError;
  String? _confirmationError;

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _backgroundColor = Color(0xFFF8FAFC);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _textGrey = Color(0xFF64748B);

  final List<String> _durationOptions = [
    '1 Day',
    '2 Days',
    '3 Days',
    '4 Days',
    '5 Days',
    '1 Week',
    '2 Weeks',
    '1 Month',
  ];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderRfqRepository();
    _rfq = widget.rfqModel ??
        ProviderRfqModel(
          id: widget.rfqId,
          title: 'Office Cleaning',
          clientCompany: 'ABC Hotel Group',
          estimatedValue: 540.0,
          duration: '5 Days',
          location: 'London',
        );

    if (_rfq.duration.isNotEmpty) {
      if (_durationOptions.contains(_rfq.duration)) {
        _estimatedCompletion = _rfq.duration;
      } else {
        _durationOptions.insert(0, _rfq.duration);
        _estimatedCompletion = _rfq.duration;
      }
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final initial = _selectedStartDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _tealColor,
              onPrimary: Colors.white,
              onSurface: _darkNavy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedStartDate = picked;
        _dateError = null;
      });
    }
  }

  bool _validate() {
    bool valid = true;
    setState(() {
      if (_selectedStartDate == null) {
        _dateError = 'Please select a project start date';
        valid = false;
      } else {
        _dateError = null;
      }

      if (!_isAvailableConfirmed) {
        _confirmationError = 'Please confirm company availability';
        valid = false;
      } else {
        _confirmationError = null;
      }
    });
    return valid;
  }

  Future<void> _sendConfirmation() async {
    if (_isSubmitting) return;

    if (!_validate()) return;

    setState(() => _isSubmitting = true);

    final submission = ProviderAvailabilitySubmission(
      rfqId: _rfq.id,
      startDate: _selectedStartDate!,
      estimatedCompletion: _estimatedCompletion,
      additionalNotes: _notesController.text.trim(),
      isAvailableConfirmed: _isAvailableConfirmed,
    );

    try {
      final assigned = await _repository.confirmAvailability(submission);

      if (mounted) {
        setState(() => _isSubmitting = false);
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ProviderProjectAssignedScreen(
              assignedProject: assigned,
              repository: _repository,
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
              'Confirmation failed: $e',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(),

            // Content Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Project Details Summary Card
                    _buildProjectDetailsCard(),
                    const SizedBox(height: 18),

                    // Project Value
                    _buildFieldLabel('Project Value'),
                    const SizedBox(height: 6),
                    _buildProjectValueBox(),
                    const SizedBox(height: 16),

                    // Start Date
                    _buildFieldLabel('Start Date'),
                    const SizedBox(height: 6),
                    _buildStartDatePicker(),
                    if (_dateError != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _dateError!,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Estimated Completion
                    _buildFieldLabel('Estimated Completion'),
                    const SizedBox(height: 6),
                    _buildEstimatedCompletionDropdown(),
                    const SizedBox(height: 16),

                    // Additional Notes
                    _buildFieldLabel('Additional Notes'),
                    const SizedBox(height: 6),
                    _buildNotesInput(),
                    const SizedBox(height: 20),

                    // Availability Confirmation Checkbox
                    _buildConfirmationCheckbox(),
                    if (_confirmationError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _confirmationError!,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Fixed Bottom Action Bar
            _buildBottomActionBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              key: const Key('provider_confirm_availability_back_button'),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: _darkNavy,
                size: 20,
              ),
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Confirm Availability',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _darkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectDetailsCard() {
    return Container(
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
                'PROJECT DETAILS',
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: _tealColor,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F7F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'RFQ Accepted',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _tealColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _rfq.title,
            style: GoogleFonts.poppins(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: _darkNavy,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.apartment_rounded,
                size: 14,
                color: Color(0xFF64748B),
              ),
              const SizedBox(width: 6),
              Text(
                _rfq.clientCompany,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: _textGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF334155),
      ),
    );
  }

  Widget _buildProjectValueBox() {
    return Container(
      height: 48,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _borderColor),
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        '£ ${_rfq.estimatedValue.toStringAsFixed(2)}',
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: _darkNavy,
        ),
      ),
    );
  }

  Widget _buildStartDatePicker() {
    final displayText = _selectedStartDate != null
        ? DateFormat('d MMM yyyy').format(_selectedStartDate!)
        : 'Select Date';

    return InkWell(
      key: const Key('provider_confirm_start_date_picker'),
      onTap: _pickStartDate,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _dateError != null ? Colors.red.shade400 : _borderColor,
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: Color(0xFF64748B),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                displayText,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  color: _selectedStartDate != null
                      ? _darkNavy
                      : const Color(0xFF94A3B8),
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF64748B),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstimatedCompletionDropdown() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.access_time_rounded,
            size: 18,
            color: Color(0xFF64748B),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                key: const Key('provider_confirm_duration_dropdown'),
                value: _estimatedCompletion,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF64748B),
                  size: 20,
                ),
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: _darkNavy,
                ),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _estimatedCompletion = val);
                  }
                },
                items: _durationOptions.map((opt) {
                  return DropdownMenuItem<String>(
                    value: opt,
                    child: Text(opt),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _borderColor),
      ),
      child: TextField(
        key: const Key('provider_confirm_notes_input'),
        controller: _notesController,
        maxLines: 4,
        style: GoogleFonts.poppins(fontSize: 13, color: _darkNavy),
        decoration: InputDecoration(
          hintText: 'Add any specific details or questions... (Optional)',
          hintStyle: GoogleFonts.poppins(
            fontSize: 12.5,
            color: const Color(0xFF94A3B8),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(12),
        ),
      ),
    );
  }

  Widget _buildConfirmationCheckbox() {
    return InkWell(
      key: const Key('provider_confirm_availability_checkbox'),
      onTap: () {
        setState(() {
          _isAvailableConfirmed = !_isAvailableConfirmed;
          if (_isAvailableConfirmed) _confirmationError = null;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: _isAvailableConfirmed ? _tealColor : Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: _isAvailableConfirmed
                    ? _tealColor
                    : const Color(0xFFCBD5E1),
                width: 1.5,
              ),
            ),
            child: _isAvailableConfirmed
                ? const Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: Colors.white,
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'We confirm our company is available to complete this project and will adhere to the specified requirements.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF334155),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          // Back button
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                key: const Key('provider_btn_confirm_back'),
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF334155),
                  side: const BorderSide(color: _borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Back',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF334155),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Send Confirmation button
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                key: const Key('provider_btn_send_confirmation'),
                onPressed: _isSubmitting ? null : _sendConfirmation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _tealColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Send Confirmation',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

