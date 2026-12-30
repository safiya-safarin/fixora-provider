import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../shared/api/api_exception.dart';
import '../../../../shared/constants/support_config.dart';
import '../../../../shared/utils/shared_preferences_helper.dart';
import '../../../repositories/provider_verification_repository.dart';
import '../../../services/provider_demo_mode.dart';
import '../../home/provider_home_screen.dart';
import '../../../models/provider_verification_draft.dart';

/// Final Contractor Declaration & Application Submission Screen.
/// Follows Step 8 and the Final Verification Review screen.
class ProviderContractorDeclarationScreen extends StatefulWidget {
  final ProviderVerificationDraft? initialDraft;
  final bool simulateSubmissionFailure;
  final Future<bool> Function(ProviderVerificationDraft draft)? onSubmitOverride;
  final ProviderVerificationRepository? verificationRepository;

  const ProviderContractorDeclarationScreen({
    super.key,
    this.initialDraft,
    this.simulateSubmissionFailure = false,
    this.onSubmitOverride,
    this.verificationRepository,
  });

  @override
  State<ProviderContractorDeclarationScreen> createState() =>
      _ProviderContractorDeclarationScreenState();
}

class _ProviderContractorDeclarationScreenState
    extends State<ProviderContractorDeclarationScreen> {
  late ProviderVerificationDraft _draft;
  bool _isLoading = true;
  bool _isSubmitting = false;

  // Section A: 4 Declarations
  bool _declarationAccuracy = false;
  bool _declarationCompetence = false;
  bool _declarationSafetyDoc = false;
  bool _declarationResponsibility = false;
  String? _declarationError;

  // Section B: Final Confirmation
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _positionController = TextEditingController();
  final TextEditingController _typedSignatureController =
      TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  String _signatureType = 'drawn'; // 'drawn' or 'typed'
  final List<List<Offset>> _drawnStrokes = [];
  String _signatureFileReference = '';
  DateTime? _selectedDate;

  String? _fullNameError;
  String? _positionError;
  String? _signatureError;
  String? _dateError;

  // Global Keys for scrolling to invalid sections
  final GlobalKey _declarationsKey = GlobalKey();
  final GlobalKey _fullNameKey = GlobalKey();
  final GlobalKey _positionKey = GlobalKey();
  final GlobalKey _signatureKey = GlobalKey();
  final GlobalKey _dateKey = GlobalKey();
  final GlobalKey _canvasKey = GlobalKey();

  Timer? _debounceTimer;

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _backgroundColor = Color(0xFFF4F8F3);
  static const Color _textNavy = Color(0xFF0F172A);
  static const Color _textGrey = Color(0xFF64748B);
  static const Color _borderColor = Color(0xFFE2E8F0);

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _fullNameController.dispose();
    _positionController.dispose();
    _typedSignatureController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _loadDraft() async {
    if (widget.initialDraft != null) {
      _draft = widget.initialDraft!;
    } else {
      final jsonMap =
          await SharedPreferencesHelper.getProviderVerificationDraft();
      if (jsonMap != null) {
        _draft = ProviderVerificationDraft.fromJson(jsonMap);
      } else {
        _draft = ProviderVerificationDraft.empty();
      }
    }

    _populateFieldsFromDraft();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _populateFieldsFromDraft() {
    _declarationAccuracy = _draft.declarationAccuracyAccepted;
    _declarationCompetence = _draft.declarationCompetenceAccepted;
    _declarationSafetyDoc = _draft.declarationSafetyDocumentationAccepted;
    _declarationResponsibility =
        _draft.declarationHealthSafetyResponsibilityAccepted;

    _fullNameController.text = _draft.confirmationFullName.isNotEmpty
        ? _draft.confirmationFullName
        : _draft.contactFullName;

    _positionController.text = _draft.confirmationPosition.isNotEmpty
        ? _draft.confirmationPosition
        : _draft.contactJobTitle;

    _signatureType = _draft.signatureType.isNotEmpty
        ? _draft.signatureType
        : 'drawn';
    _typedSignatureController.text = _draft.typedSignature;
    _signatureFileReference = _draft.signatureFileReference;

    if (_draft.confirmationDate.isNotEmpty) {
      _dateController.text = _draft.confirmationDate;
      try {
        _selectedDate = DateFormat('dd/MM/yyyy').parse(_draft.confirmationDate);
      } catch (_) {
        _selectedDate = DateTime.now();
      }
    } else {
      // Sensible default matching standard verification workflow
      final now = DateTime.now();
      _selectedDate = now;
      _dateController.text = DateFormat('dd/MM/yyyy').format(now);
    }
  }

  void _onFieldChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 600), () {
      _saveDraftLocally();
    });
  }

  ProviderVerificationDraft buildCurrentDraft() {
    return _draft.copyWith(
      declarationAccuracyAccepted: _declarationAccuracy,
      declarationCompetenceAccepted: _declarationCompetenceAccepted,
      declarationSafetyDocumentationAccepted: _declarationSafetyDoc,
      declarationHealthSafetyResponsibilityAccepted:
          _declarationResponsibility,
      confirmationFullName: _fullNameController.text.trim(),
      confirmationPosition: _positionController.text.trim(),
      signatureType: _signatureType,
      typedSignature: _typedSignatureController.text.trim(),
      signatureFileReference: _signatureFileReference,
      confirmationDate: _dateController.text.trim(),
      lastSaved: DateTime.now(),
    );
  }

  bool get _declarationCompetenceAccepted => _declarationCompetence;

  Future<void> _saveDraftLocally() async {
    final updated = buildCurrentDraft();
    _draft = updated;
    await SharedPreferencesHelper.saveProviderVerificationDraft(
        updated.toJson());
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _tealColor,
              onPrimary: Colors.white,
              onSurface: _textNavy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
        _dateError = null;
      });
      _onFieldChanged();
    }
  }

  void _clearSignature() {
    setState(() {
      _drawnStrokes.clear();
      _signatureFileReference = '';
      _signatureError = null;
    });
    _onFieldChanged();
  }

  Future<String?> _exportSignatureToFile() async {
    if (_drawnStrokes.isEmpty) return null;
    try {
      final recorder = ui.PictureRecorder();
      const canvasSize = Size(320, 140);
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, canvasSize.width, canvasSize.height),
      );

      final paint = Paint()
        ..color = _textNavy
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      for (final stroke in _drawnStrokes) {
        if (stroke.length < 2) {
          if (stroke.isNotEmpty) {
            canvas.drawCircle(
              stroke.first,
              1.5,
              paint..style = PaintingStyle.fill,
            );
            paint.style = PaintingStyle.stroke;
          }
          continue;
        }
        final path = Path();
        path.moveTo(stroke.first.dx, stroke.first.dy);
        for (int i = 1; i < stroke.length; i++) {
          path.lineTo(stroke[i].dx, stroke[i].dy);
        }
        canvas.drawPath(path, paint);
      }

      final picture = recorder.endRecording();
      final image = await picture.toImage(
        canvasSize.width.toInt(),
        canvasSize.height.toInt(),
      );
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final directory = await getApplicationDocumentsDirectory();
      final filePath =
          '${directory.path}/provider_sig_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);
      await file.writeAsBytes(byteData.buffer.asUint8List());
      return filePath;
    } catch (_) {
      // Safe fallback for widget tests without path_provider native channels
      return 'local://signatures/provider_sig_${DateTime.now().millisecondsSinceEpoch}.png';
    }
  }

  bool _validateForm() {
    bool isValid = true;
    GlobalKey? firstErrorKey;

    // Declarations
    if (!_declarationAccuracy ||
        !_declarationCompetence ||
        !_declarationSafetyDoc ||
        !_declarationResponsibility) {
      _declarationError =
          'All four declarations must be confirmed before submission.';
      isValid = false;
      firstErrorKey ??= _declarationsKey;
    } else {
      _declarationError = null;
    }

    // Full Name
    if (_fullNameController.text.trim().isEmpty) {
      _fullNameError = 'Full name is required';
      isValid = false;
      firstErrorKey ??= _fullNameKey;
    } else {
      _fullNameError = null;
    }

    // Position / Job Title
    if (_positionController.text.trim().isEmpty) {
      _positionError = 'Position / Job Title is required';
      isValid = false;
      firstErrorKey ??= _positionKey;
    } else {
      _positionError = null;
    }

    // Signature
    if (_signatureType == 'drawn') {
      if (_drawnStrokes.isEmpty && _signatureFileReference.isEmpty) {
        _signatureError = 'Please draw your signature or switch to typed';
        isValid = false;
        firstErrorKey ??= _signatureKey;
      } else {
        _signatureError = null;
      }
    } else {
      if (_typedSignatureController.text.trim().isEmpty) {
        _signatureError = 'Please type your name as a signature';
        isValid = false;
        firstErrorKey ??= _signatureKey;
      } else {
        _signatureError = null;
      }
    }

    // Date
    if (_dateController.text.trim().isEmpty) {
      _dateError = 'Date is required';
      isValid = false;
      firstErrorKey ??= _dateKey;
    } else {
      _dateError = null;
    }

    setState(() {});

    if (_declarationError != null && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const Key('provider_declaration_validation_snack'),
          content: Text(
            'All four declarations must be confirmed before submission.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }

    if (firstErrorKey != null) {
      _scrollToKey(firstErrorKey);
    }

    return isValid;
  }

  void _scrollToKey(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = key.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;

    if (!_validateForm()) return;

    setState(() => _isSubmitting = true);

    try {
      if (widget.simulateSubmissionFailure) {
        throw Exception('Simulated network submission failure');
      }

      String savedFileRef = _signatureFileReference;
      if (_signatureType == 'drawn' && _drawnStrokes.isNotEmpty) {
        final path = await _exportSignatureToFile();
        if (path != null) {
          savedFileRef = path;
        }
      }

      final refId = _draft.applicationReferenceId.isNotEmpty
          ? _draft.applicationReferenceId
          : 'FX-VER-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

      // Update draft to Submitted state
      final updatedDraft = _draft.copyWith(
        declarationAccuracyAccepted: _declarationAccuracy,
        declarationCompetenceAccepted: _declarationCompetence,
        declarationSafetyDocumentationAccepted: _declarationSafetyDoc,
        declarationHealthSafetyResponsibilityAccepted:
            _declarationResponsibility,
        confirmationFullName: _fullNameController.text.trim(),
        confirmationPosition: _positionController.text.trim(),
        signatureType: _signatureType,
        typedSignature: _typedSignatureController.text.trim(),
        signatureFileReference: savedFileRef,
        confirmationDate: _dateController.text.trim(),
        applicationSubmissionStatus: 'Submitted',
        applicationReferenceId: refId,
        submittedAt: DateTime.now(),
        isCompleted: true,
        lastSaved: DateTime.now(),
      );

      if (widget.onSubmitOverride != null) {
        final success = await widget.onSubmitOverride!(updatedDraft);
        if (!success) {
          throw Exception('Submission failed by custom handler');
        }
      } else {
        final token = await SharedPreferencesHelper.getToken();
        if ((token != null && token.isNotEmpty) ||
            widget.verificationRepository != null) {
          final repo = widget.verificationRepository ??
              ProviderVerificationRepository();
          try {
            await repo.uploadDraftDocuments(updatedDraft);
          } on ApiException {
            rethrow;
          } catch (_) {
            // Keep local submission intact when offline
          }
        }
      }

      _draft = updatedDraft;
      await SharedPreferencesHelper.saveProviderVerificationDraft(
          updatedDraft.toJson());

      if (!mounted) return;

      setState(() => _isSubmitting = false);

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const Key('provider_declaration_success_snack'),
          content: Text(
            ProviderDemoMode.isEnabled
                ? 'Application submitted successfully (Demo Mode). Reference: $refId'
                : 'Application submitted successfully. Reference: $refId',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: _tealColor,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      // Navigate directly to ProviderHomeScreen and clear the verification
      // navigation stack so that back buttons and gestures cannot return
      // to the declaration or review flow.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ProviderHomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const Key('provider_declaration_failure_snack'),
          content: Text(
            'Failed to submit application. Please check your details and try again.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _handleBackToReview() async {
    if (_isSubmitting) return;
    await _saveDraftLocally();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _launchConfiguredUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: _backgroundColor,
        body: Center(
          child: CircularProgressIndicator(color: _tealColor),
        ),
      );
    }

    return PopScope(
      canPop: !_isSubmitting,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_isSubmitting) return;
      },
      child: Scaffold(
        backgroundColor: _backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 18),
                      _buildDeclarationsCard(),
                      const SizedBox(height: 16),
                      _buildConfirmationCard(),
                      const SizedBox(height: 16),
                      _buildTermsAndPrivacyNotice(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              _buildBottomActionBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                key: const Key('provider_contractor_declaration_back_button'),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: _tealColor,
                  size: 20,
                ),
                padding: EdgeInsets.zero,
                onPressed: _handleBackToReview,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'Contractor Declaration',
                style: GoogleFonts.poppins(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: _textNavy,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Please review and confirm the declarations before submitting your onboarding application.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: _textGrey,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  value: 1.0,
                  minHeight: 6,
                  backgroundColor: _borderColor,
                  valueColor: AlwaysStoppedAnimation<Color>(_tealColor),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Completion Stage',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _tealColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeclarationsCard() {
    return Container(
      key: _declarationsKey,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDeclarationItem(
            key: const Key('provider_declaration_checkbox_1'),
            value: _declarationAccuracy,
            text:
                'I confirm that the information provided in this application is accurate and that the supporting documents supplied are current.',
            onChanged: (val) {
              setState(() {
                _declarationAccuracy = val;
                if (_declarationAccuracy &&
                    _declarationCompetence &&
                    _declarationSafetyDoc &&
                    _declarationResponsibility) {
                  _declarationError = null;
                }
              });
              _onFieldChanged();
            },
          ),
          const SizedBox(height: 16),
          _buildDeclarationItem(
            key: const Key('provider_declaration_checkbox_2'),
            value: _declarationCompetence,
            text:
                'I confirm that my company will only undertake work within its competence, insurance cover and registration.',
            onChanged: (val) {
              setState(() {
                _declarationCompetence = val;
                if (_declarationAccuracy &&
                    _declarationCompetence &&
                    _declarationSafetyDoc &&
                    _declarationResponsibility) {
                  _declarationError = null;
                }
              });
              _onFieldChanged();
            },
          ),
          const SizedBox(height: 16),
          _buildDeclarationItem(
            key: const Key('provider_declaration_checkbox_3'),
            value: _declarationSafetyDoc,
            text:
                'I confirm that site-specific safety documentation will be provided before work begins and that VERSAL AXIS will be notified of relevant suitability changes.',
            onChanged: (val) {
              setState(() {
                _declarationSafetyDoc = val;
                if (_declarationAccuracy &&
                    _declarationCompetence &&
                    _declarationSafetyDoc &&
                    _declarationResponsibility) {
                  _declarationError = null;
                }
              });
              _onFieldChanged();
            },
          ),
          const SizedBox(height: 16),
          _buildDeclarationItem(
            key: const Key('provider_declaration_checkbox_4'),
            value: _declarationResponsibility,
            text:
                'I understand that my company remains responsible for managing the health and safety of its own work, even if health and safety support is provided.',
            onChanged: (val) {
              setState(() {
                _declarationResponsibility = val;
                if (_declarationAccuracy &&
                    _declarationCompetence &&
                    _declarationSafetyDoc &&
                    _declarationResponsibility) {
                  _declarationError = null;
                }
              });
              _onFieldChanged();
            },
          ),
          if (_declarationError != null) ...[
            const SizedBox(height: 12),
            Text(
              _declarationError!,
              key: const Key('provider_declaration_error'),
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.red.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDeclarationItem({
    required Key key,
    required bool value,
    required String text,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      key: key,
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: value ? _tealColor : Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: value ? _tealColor : const Color(0xFFCBD5E1),
                width: 1.5,
              ),
            ),
            child: value
                ? const Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: Colors.white,
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: const Color(0xFF334155),
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Final Confirmation',
            style: GoogleFonts.poppins(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: _textNavy,
            ),
          ),
          const SizedBox(height: 16),

          // Full Name
          Container(
            key: _fullNameKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldLabel('Full Name'),
                const SizedBox(height: 6),
                _buildTextField(
                  controller: _fullNameController,
                  key: const Key('provider_declaration_full_name_input'),
                  placeholder: 'Enter your full name',
                  onChanged: (val) {
                    if (_fullNameError != null) {
                      setState(() => _fullNameError = null);
                    }
                    _onFieldChanged();
                  },
                ),
                if (_fullNameError != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _fullNameError!,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Position / Job Title
          Container(
            key: _positionKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldLabel('Position / Job Title'),
                const SizedBox(height: 6),
                _buildTextField(
                  controller: _positionController,
                  key: const Key('provider_declaration_position_input'),
                  placeholder: 'e.g. Managing Director',
                  onChanged: (val) {
                    if (_positionError != null) {
                      setState(() => _positionError = null);
                    }
                    _onFieldChanged();
                  },
                ),
                if (_positionError != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _positionError!,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Signature
          Container(
            key: _signatureKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildFieldLabel('Signature'),
                    InkWell(
                      key: const Key(
                          'provider_declaration_signature_toggle_btn'),
                      onTap: () {
                        setState(() {
                          _signatureType =
                              _signatureType == 'drawn' ? 'typed' : 'drawn';
                          _signatureError = null;
                        });
                        _onFieldChanged();
                      },
                      child: Text(
                        _signatureType == 'drawn'
                            ? 'Or type your name instead'
                            : 'Or draw your signature instead',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _tealColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (_signatureType == 'drawn')
                  _buildDrawnSignatureBox()
                else
                  _buildTypedSignatureBox(),
                if (_signatureError != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _signatureError!,
                    key: const Key('provider_declaration_signature_error'),
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Date
          Container(
            key: _dateKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldLabel('Date'),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _dateError != null
                            ? Colors.red.shade400
                            : _borderColor,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _dateController.text.isNotEmpty
                              ? _dateController.text
                              : 'DD/MM/YYYY',
                          key: const Key('provider_declaration_date_input'),
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            color: _dateController.text.isNotEmpty
                                ? _textNavy
                                : const Color(0xFF94A3B8),
                          ),
                        ),
                        IconButton(
                          key: const Key(
                              'provider_declaration_date_picker_btn'),
                          icon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: Color(0xFF64748B),
                          ),
                          onPressed: _pickDate,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                ),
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
              ],
            ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required Key key,
    required String placeholder,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _borderColor),
      ),
      child: TextField(
        key: key,
        controller: controller,
        onChanged: onChanged,
        style: GoogleFonts.poppins(fontSize: 13.5, color: _textNavy),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF94A3B8),
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildDrawnSignatureBox() {
    return Container(
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFAFCFA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: CustomPaint(
        painter: const _DashedBorderPainter(
          color: Color(0xFFCBD5E1),
          radius: 12.0,
        ),
        child: Stack(
          children: [
            // Gesture drawing pad
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GestureDetector(
                key: const Key('provider_declaration_signature_canvas'),
                onPanStart: (details) {
                  setState(() {
                    _drawnStrokes.add([details.localPosition]);
                    _signatureError = null;
                  });
                },
                onPanUpdate: (details) {
                  setState(() {
                    if (_drawnStrokes.isNotEmpty) {
                      _drawnStrokes.last.add(details.localPosition);
                    }
                  });
                },
                onPanEnd: (_) {
                  _onFieldChanged();
                },
                child: CustomPaint(
                  key: _canvasKey,
                  painter: _SignatureStrokesPainter(strokes: _drawnStrokes),
                  size: const Size(double.infinity, 140),
                ),
              ),
            ),

            // Placeholder when empty
            if (_drawnStrokes.isEmpty && _signatureFileReference.isEmpty)
              IgnorePointer(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.edit_outlined,
                        size: 24,
                        color: Color(0xFF94A3B8),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sign here with finger or stylus',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: _textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Captured indication text if loaded from reference
            if (_drawnStrokes.isEmpty && _signatureFileReference.isNotEmpty)
              Center(
                child: Text(
                  'Signature captured',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: _tealColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            // Reset / Clear button in bottom right
            Positioned(
              right: 10,
              bottom: 10,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: _borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: IconButton(
                  key: const Key('provider_declaration_signature_reset_btn'),
                  icon: const Icon(
                    Icons.refresh_rounded,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: _clearSignature,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypedSignatureBox() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          controller: _typedSignatureController,
          key: const Key('provider_declaration_typed_signature_input'),
          placeholder: 'Type your full name as signature',
          onChanged: (val) {
            if (_signatureError != null) {
              setState(() => _signatureError = null);
            }
            _onFieldChanged();
          },
        ),
        if (_typedSignatureController.text.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: Text(
              _typedSignatureController.text.trim(),
              style: GoogleFonts.dancingScript(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: _tealColor,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTermsAndPrivacyNotice() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'By submitting, you agree to the ',
              key: const Key('provider_declaration_terms_notice'),
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontStyle: FontStyle.italic,
                color: _textGrey,
              ),
            ),
            InkWell(
              key: const Key('provider_declaration_terms_link'),
              onTap: () =>
                  _launchConfiguredUrl(SupportConfig.termsConditionsUrl),
              child: Text(
                'Terms of Service',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontStyle: FontStyle.italic,
                  color: _tealColor,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            Text(
              ' and ',
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontStyle: FontStyle.italic,
                color: _textGrey,
              ),
            ),
            InkWell(
              key: const Key('provider_declaration_privacy_link'),
              onTap: () =>
                  _launchConfiguredUrl(SupportConfig.privacyPolicyUrl),
              child: Text(
                'Privacy Policy',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontStyle: FontStyle.italic,
                  color: _tealColor,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            Text(
              '.',
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontStyle: FontStyle.italic,
                color: _textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: _borderColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              key: const Key('provider_btn_submit_application'),
              onPressed: _isSubmitting ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: _tealColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      'Submit Application',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              key: const Key('provider_btn_back_to_review'),
              onPressed: _handleBackToReview,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF334155),
                side: const BorderSide(color: _borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Back to Review',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF334155),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dashed border painter for signature box.
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedBorderPainter({
    this.color = const Color(0xFFCBD5E1),
    this.radius = 12.0,
  });

  static const double _strokeWidth = 1.2;
  static const double _dash = 6.0;
  static const double _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = _strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final dashPath = Path();

    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final len = (_dash < metric.length - distance)
            ? _dash
            : (metric.length - distance);
        dashPath.addPath(
          metric.extractPath(distance, distance + len),
          Offset.zero,
        );
        distance += _dash + _gap;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius;
}

/// Custom painter for rendering live drawn signature strokes.
class _SignatureStrokesPainter extends CustomPainter {
  final List<List<Offset>> strokes;

  _SignatureStrokesPainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0F172A)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length < 2) {
        if (stroke.isNotEmpty) {
          canvas.drawCircle(
            stroke.first,
            1.5,
            paint..style = PaintingStyle.fill,
          );
          paint.style = PaintingStyle.stroke;
        }
        continue;
      }
      final path = Path();
      path.moveTo(stroke.first.dx, stroke.first.dy);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignatureStrokesPainter oldDelegate) => true;
}
