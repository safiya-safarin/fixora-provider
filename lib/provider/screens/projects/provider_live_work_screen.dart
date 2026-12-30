import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../widgets/provider_bottom_nav_widget.dart';
import '../../models/provider_execution_models.dart';
import '../../models/provider_project_model.dart';
import 'provider_completion_report_screen.dart';
import '../../repositories/provider_execution_repository.dart';

/// Screen 2 – Live Work Session
/// Displays live elapsed session timer, 4 quick actions (Upload Photos, Add Notes,
/// Add Materials, Report Issue), recent project activity timeline, and Complete Work action.
class ProviderLiveWorkScreen extends StatefulWidget {
  final String projectId;
  final ProviderProjectModel? preloadedProject;
  final IProviderExecutionRepository? repository;
  final Future<FilePickerResult?> Function()? filePickerOverride;

  const ProviderLiveWorkScreen({
    super.key,
    required this.projectId,
    this.preloadedProject,
    this.repository,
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
  State<ProviderLiveWorkScreen> createState() => _ProviderLiveWorkScreenState();
}

class _ProviderLiveWorkScreenState extends State<ProviderLiveWorkScreen> {
  late final IProviderExecutionRepository _repository;
  ProviderProjectModel? _project;
  ProviderWorkSessionModel? _session;
  List<ProviderProjectActivityModel> _activities = [];
  bool _isLoading = true;

  Timer? _ticker;
  String _elapsedDisplay = '00:00:00';
  bool _isCompleting = false;
  bool _isTogglingPause = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderExecutionRepository();
    _project = widget.preloadedProject;
    _initializeSession();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _initializeSession() async {
    setState(() => _isLoading = true);

    try {
      _project ??= await _repository.getProject(widget.projectId);

      // Retrieve or start the session
      var activeSession = await _repository.getActiveSession(widget.projectId);
      activeSession ??= await _repository.startWork(widget.projectId);
      _session = activeSession;

      // Load activities
      _activities = await _repository.getActivities(widget.projectId);

      _startTimer();
    } catch (e) {
      debugPrint('Error initializing live work session: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _startTimer() {
    _ticker?.cancel();
    _updateTimer();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        _updateTimer();
      }
    });
  }

  void _updateTimer() {
    if (_session == null) return;
    if (_session!.isPaused) {
      if (_elapsedDisplay == '00:00:00') {
        setState(() => _elapsedDisplay = _session!.formattedElapsed);
      }
      return;
    }
    setState(() {
      _elapsedDisplay = _session!.formattedElapsed;
    });
  }

  Future<void> _handleTogglePauseResume() async {
    if (_session == null || _isTogglingPause) return;
    setState(() => _isTogglingPause = true);

    try {
      final isCurrentlyPaused = _session!.isPaused;
      ProviderWorkSessionModel updated;
      final repo = _repository;
      if (repo is IProviderLiveWorkControls) {
        updated = isCurrentlyPaused
            ? await repo.resumeWork(widget.projectId)
            : await repo.pauseWork(widget.projectId);
      } else {
        updated = _session!.copyWith(isPaused: !isCurrentlyPaused);
      }
      final updatedActivities = await _repository.getActivities(widget.projectId);
      if (!mounted) return;
      setState(() {
        _session = updated;
        if (updatedActivities.isNotEmpty) {
          _activities = updatedActivities;
        }
        _elapsedDisplay = updated.formattedElapsed;
        _isTogglingPause = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isTogglingPause = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not update session state: $e',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  // ── QUICK ACTIONS ──

  Future<void> _handleUploadPhotos() async {
    String? chosenFile;
    if (widget.filePickerOverride != null) {
      final res = await widget.filePickerOverride!();
      if (res != null && res.files.isNotEmpty) {
        chosenFile = res.files.first.path ?? res.files.first.name;
      }
    } else {
      try {
        final res = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );
        if (res != null && res.files.isNotEmpty) {
          chosenFile = res.files.first.path ?? res.files.first.name;
        }
      } catch (e) {
        // Fallback for environment without native file picker
        chosenFile = 'site_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      }
    }

    if (chosenFile != null && chosenFile.isNotEmpty) {
      final act = await _repository.uploadPhoto(widget.projectId, chosenFile);
      if (mounted) {
        setState(() {
          _activities.insert(0, act);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Photo uploaded successfully!',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: ProviderLiveWorkScreen._tealColor,
          ),
        );
      }
    }
  }

  Future<void> _handleAddNotes() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Add Project Note',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: ProviderLiveWorkScreen._darkNavy,
          ),
        ),
        content: TextField(
          key: const Key('provider_input_note_text'),
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Enter observations or notes...',
            hintStyle: GoogleFonts.poppins(fontSize: 13, color: Colors.grey),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: ProviderLiveWorkScreen._borderColor,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            key: const Key('provider_btn_save_note'),
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.of(ctx).pop(controller.text.trim());
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ProviderLiveWorkScreen._tealColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save Note'),
          ),
        ],
      ),
    ).then((note) async {
      if (note != null && note is String && note.isNotEmpty) {
        final act = await _repository.addNote(widget.projectId, note);
        if (mounted) {
          setState(() {
            _activities.insert(0, act);
          });
        }
      }
    });
  }

  Future<void> _handleAddMaterials() async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final notesCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Record Materials Used',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: ProviderLiveWorkScreen._darkNavy,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('provider_input_material_name'),
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Material Name',
                  hintText: 'e.g. Cleaning Solution, Filters',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('provider_input_material_quantity'),
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('provider_input_material_notes'),
                controller: notesCtrl,
                decoration: InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('provider_btn_save_material'),
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                final qty = double.tryParse(qtyCtrl.text.trim()) ?? 1.0;
                Navigator.of(ctx).pop(
                  ProviderProjectMaterialModel(
                    id: 'MAT-${DateTime.now().millisecondsSinceEpoch}',
                    projectId: widget.projectId,
                    name: nameCtrl.text.trim(),
                    quantity: qty,
                    notes: notesCtrl.text.trim(),
                    recordedAt: DateTime.now(),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ProviderLiveWorkScreen._tealColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add Material'),
          ),
        ],
      ),
    ).then((material) async {
      if (material != null && material is ProviderProjectMaterialModel) {
        await _repository.addMaterial(widget.projectId, material);
        if (mounted) {
          setState(() {
            _activities.insert(
              0,
              ProviderProjectActivityModel(
                id: 'ACT-MAT-${DateTime.now().millisecondsSinceEpoch}',
                projectId: widget.projectId,
                title: 'Material recorded: ${material.name}',
                description: 'Quantity: ${material.quantity} ${material.unit}',
                timestamp: DateTime.now(),
                type: 'material',
              ),
            );
          });
        }
      }
    });
  }

  Future<void> _handleReportIssue() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFEF4444),
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              'Report Issue',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: ProviderLiveWorkScreen._darkNavy,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('provider_input_issue_title'),
              controller: titleCtrl,
              decoration: InputDecoration(
                labelText: 'Issue Title',
                hintText: 'e.g. Blocked Access, Power Outage',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('provider_input_issue_desc'),
              controller: descCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Description',
                hintText: 'Explain the issue encountered...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('provider_btn_submit_issue'),
            onPressed: () {
              if (titleCtrl.text.trim().isNotEmpty) {
                Navigator.of(ctx).pop({
                  'title': titleCtrl.text.trim(),
                  'desc': descCtrl.text.trim(),
                });
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            child: const Text('Report Issue'),
          ),
        ],
      ),
    ).then((res) async {
      if (res != null && res is Map<String, String>) {
        final act = await _repository.reportIssue(
          widget.projectId,
          res['title'] ?? '',
          res['desc'] ?? '',
        );
        if (mounted) {
          setState(() {
            _activities.insert(0, act);
          });
        }
      }
    });
  }

  // ── COMPLETE WORK ──

  Future<void> _handleCompleteWork() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Complete Work?',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: ProviderLiveWorkScreen._darkNavy,
          ),
        ),
        content: Text(
          'Are you ready to finish this work session and generate the completion report?',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: ProviderLiveWorkScreen._bodyGrey,
          ),
        ),
        actions: [
          TextButton(
            key: const Key('provider_dialog_cancel_complete'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Keep Working',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            key: const Key('provider_dialog_confirm_complete'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: ProviderLiveWorkScreen._tealColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Complete Work'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isCompleting = true);

    try {
      final report = await _repository.completeWork(widget.projectId);
      if (mounted) {
        setState(() => _isCompleting = false);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProviderCompletionReportScreen(
              projectId: widget.projectId,
              preloadedProject: _project,
              preloadedReport: report,
              repository: _repository,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isCompleting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error completing work: $e',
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
      backgroundColor: ProviderLiveWorkScreen._backgroundColor,
      appBar: _buildHeader(),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: ProviderLiveWorkScreen._tealColor,
                ),
              )
            : _buildContent(),
      ),
      bottomNavigationBar: const ProviderBottomNavWidget(currentIndex: 2),
    );
  }

  PreferredSizeWidget _buildHeader() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: Container(
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  key: const Key('provider_live_work_btn_back'),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: ProviderLiveWorkScreen._darkNavy,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _project?.title.isNotEmpty == true
                            ? _project!.title
                            : 'ABC Business Centre',
                        key: const Key('provider_live_project_title'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: ProviderLiveWorkScreen._darkNavy,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: (_session?.isPaused == true)
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              (_session?.isPaused == true)
                                  ? 'PAUSED'
                                  : 'IN PROGRESS',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: (_session?.isPaused == true)
                                    ? const Color(0xFFB45309)
                                    : const Color(0xFF0D6B5C),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('provider_live_work_btn_more'),
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: ProviderLiveWorkScreen._bodyGrey,
                  ),
                  onPressed: () {},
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
          // 1. Session Timer Card
          _buildSessionTimerCard(),

          const SizedBox(height: 18),

          // 2. Quick Action Grid (2x2)
          _buildQuickActionGrid(),

          const SizedBox(height: 20),

          // 3. Recent Activity Section
          _buildRecentActivitySection(),

          const SizedBox(height: 24),

          // 4. Complete Work Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              key: const Key('provider_btn_complete_work'),
              onPressed: _isCompleting ? null : _handleCompleteWork,
              style: ElevatedButton.styleFrom(
                backgroundColor: ProviderLiveWorkScreen._tealColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isCompleting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Complete Work',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSessionTimerCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProviderLiveWorkScreen._borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Column(
        children: [
          Text(
            'SESSION TIME',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: ProviderLiveWorkScreen._labelGrey,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _elapsedDisplay,
            key: const Key('provider_live_session_timer'),
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: ProviderLiveWorkScreen._tealColor,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            key: const Key('provider_live_btn_pause_resume'),
            onTap: _isTogglingPause ? null : _handleTogglePauseResume,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: (_session?.isPaused == true)
                    ? const Color(0xFFE6F7F2)
                    : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isTogglingPause)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Icon(
                      (_session?.isPaused == true)
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      size: 16,
                      color: (_session?.isPaused == true)
                          ? ProviderLiveWorkScreen._tealColor
                          : const Color(0xFFB45309),
                    ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      (_session?.isPaused == true)
                          ? 'Resume Session'
                          : 'Pause Session',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: (_session?.isPaused == true)
                            ? ProviderLiveWorkScreen._tealColor
                            : const Color(0xFFB45309),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.45,
      children: [
        // Action 1: Upload Photos
        _buildActionTile(
          key: const Key('provider_action_upload_photos'),
          icon: Icons.camera_alt_outlined,
          iconBgColor: ProviderLiveWorkScreen._lightMint,
          iconColor: ProviderLiveWorkScreen._tealColor,
          label: 'Upload Photos',
          onTap: _handleUploadPhotos,
        ),
        // Action 2: Add Notes
        _buildActionTile(
          key: const Key('provider_action_add_notes'),
          icon: Icons.edit_note_rounded,
          iconBgColor: ProviderLiveWorkScreen._lightMint,
          iconColor: ProviderLiveWorkScreen._tealColor,
          label: 'Add Notes',
          onTap: _handleAddNotes,
        ),
        // Action 3: Add Materials
        _buildActionTile(
          key: const Key('provider_action_add_materials'),
          icon: Icons.inventory_2_outlined,
          iconBgColor: ProviderLiveWorkScreen._lightMint,
          iconColor: ProviderLiveWorkScreen._tealColor,
          label: 'Add Materials',
          onTap: _handleAddMaterials,
        ),
        // Action 4: Report Issue
        _buildActionTile(
          key: const Key('provider_action_report_issue'),
          icon: Icons.warning_amber_rounded,
          iconBgColor: const Color(0xFFFEE2E2),
          iconColor: const Color(0xFFDC2626),
          label: 'Report Issue',
          onTap: _handleReportIssue,
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required Key key,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ProviderLiveWorkScreen._borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.015),
              blurRadius: 6,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ProviderLiveWorkScreen._darkNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitySection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProviderLiveWorkScreen._borderColor),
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
                'RECENT ACTIVITY',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: ProviderLiveWorkScreen._labelGrey,
                  letterSpacing: 0.8,
                ),
              ),
              const Icon(
                Icons.more_horiz_rounded,
                color: ProviderLiveWorkScreen._bodyGrey,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_activities.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  'No activity recorded yet.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: ProviderLiveWorkScreen._bodyGrey,
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _activities.length,
              separatorBuilder: (_, __) => const Divider(height: 20),
              itemBuilder: (context, index) {
                final act = _activities[index];
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: act.type == 'issue'
                            ? const Color(0xFFFEE2E2)
                            : ProviderLiveWorkScreen._lightMint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getActivityIcon(act.type),
                        color: act.type == 'issue'
                            ? const Color(0xFFDC2626)
                            : ProviderLiveWorkScreen._tealColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            act.title,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: ProviderLiveWorkScreen._darkNavy,
                            ),
                          ),
                          if (act.description != null &&
                              act.description!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              act.description!,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: ProviderLiveWorkScreen._bodyGrey,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      act.timeAgo,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: ProviderLiveWorkScreen._labelGrey,
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  IconData _getActivityIcon(String type) {
    switch (type) {
      case 'start':
        return Icons.play_arrow_rounded;
      case 'photo':
        return Icons.camera_alt_outlined;
      case 'note':
        return Icons.edit_note_rounded;
      case 'material':
        return Icons.inventory_2_outlined;
      case 'issue':
        return Icons.warning_amber_rounded;
      default:
        return Icons.check_circle_outline_rounded;
    }
  }
}
