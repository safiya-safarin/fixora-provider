import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../shared/api/api_exception.dart';
import '../../../shared/utils/shared_preferences_helper.dart';
import '../../api/provider_api_service.dart';
import '../../widgets/provider_bottom_nav_widget.dart';

/// Provider Services & Coverage Screen matching the 3 UI reference screenshots.
/// Features Services Offered (with toggles, descriptions, expandable 5 more services),
/// Service Coverage (removable chips, region dropdown, city/postcode input + Add button),
/// Additional Details (Emergency 24/7 toggle, Operating Hours editor with validation, Provider Notes),
/// Save Changes & Cancel action buttons, security footer, and Provider bottom navigation.
class ProviderServicesCoverageScreen extends StatefulWidget {
  final ProviderApiService? apiService;

  const ProviderServicesCoverageScreen({super.key, this.apiService});

  @override
  State<ProviderServicesCoverageScreen> createState() =>
      _ProviderServicesCoverageScreenState();
}

class _ProviderServicesCoverageScreenState
    extends State<ProviderServicesCoverageScreen> {
  // ── SERVICES OFFERED STATE ──
  final Map<String, bool> _serviceStates = {
    'Plumbing': true,
    'Electrical': true,
    'HVAC & Air Conditioning': false,
    'Carpentry & Joinery': false,
    'Painting & Decorating': false,
    'Roofing & Guttering': false,
    'Cleaning & Janitorial': false,
    'Security & Fire Safety': false,
  };

  late final TextEditingController _plumbingDescriptionController;
  bool _isMoreServicesExpanded = false;

  // ── SERVICE COVERAGE STATE ──
  final List<String> _coverageAreas = [
    'London (Central)',
    'Greater London',
    'W1B, W1C',
  ];

  String _selectedRegion = 'Select Region';
  final List<String> _regionOptions = [
    'Select Region',
    'Greater London',
    'South East England',
    'East of England',
    'Midlands',
    'North West',
    'North East & Yorkshire',
    'Scotland',
    'Wales',
    'Northern Ireland',
  ];

  late final TextEditingController _cityPostcodeController;

  // ── ADDITIONAL DETAILS STATE ──
  bool _isEmergencyAvailable = true;
  TimeOfDay _openingTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _closingTime = const TimeOfDay(hour: 18, minute: 0);
  late final TextEditingController _notesController;

  // ── GENERAL STATE ──
  bool _isLoading = false;
  bool _isDirty = false;
  String _versionString = 'Version 2.4.0 (Build 856)';
  late final ProviderApiService _apiService;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ProviderApiService();
    _initControllers();
    _loadInitialData();
    _loadAppVersion();
  }

  void _initControllers() {
    _plumbingDescriptionController = TextEditingController(
      text:
          'Residential and commercial plumbing repairs, leak detection, and installations.',
    );
    _cityPostcodeController = TextEditingController();
    _notesController = TextEditingController();

    void markDirty() {
      if (!_isDirty && mounted) {
        setState(() => _isDirty = true);
      }
    }

    _plumbingDescriptionController.addListener(markDirty);
    _notesController.addListener(markDirty);
  }

  Future<void> _loadInitialData() async {
    try {
      final savedData =
          await SharedPreferencesHelper.getProviderServicesCoverage();
      if (savedData != null && mounted) {
        setState(() {
          if (savedData['serviceStates'] is Map) {
            final map = Map<String, dynamic>.from(savedData['serviceStates']);
            map.forEach((k, v) {
              if (_serviceStates.containsKey(k) && v is bool) {
                _serviceStates[k] = v;
              }
            });
          }
          if (savedData['plumbingDescription'] is String) {
            _plumbingDescriptionController.text =
                savedData['plumbingDescription'] as String;
          }
          if (savedData['coverageAreas'] is List) {
            _coverageAreas.clear();
            _coverageAreas.addAll(
              (savedData['coverageAreas'] as List).map((e) => e.toString()),
            );
          }
          if (savedData['selectedRegion'] is String &&
              _regionOptions.contains(savedData['selectedRegion'])) {
            _selectedRegion = savedData['selectedRegion'] as String;
          }
          if (savedData['isEmergencyAvailable'] is bool) {
            _isEmergencyAvailable = savedData['isEmergencyAvailable'] as bool;
          }
          if (savedData['openingHour'] is int &&
              savedData['openingMinute'] is int) {
            _openingTime = TimeOfDay(
              hour: savedData['openingHour'] as int,
              minute: savedData['openingMinute'] as int,
            );
          }
          if (savedData['closingHour'] is int &&
              savedData['closingMinute'] is int) {
            _closingTime = TimeOfDay(
              hour: savedData['closingHour'] as int,
              minute: savedData['closingMinute'] as int,
            );
          }
          if (savedData['notes'] is String) {
            _notesController.text = savedData['notes'] as String;
          }
          _isDirty = false;
        });
      }

      final token = await SharedPreferencesHelper.getToken();
      if ((token != null && token.isNotEmpty) || widget.apiService != null) {
        final results = await Future.wait([
          _apiService.getServices(),
          _apiService.getServiceArea(),
        ]);
        if (mounted && !_isDirty) {
          _applyRemoteServicesAndArea(results[0], results[1]);
        }
      }
    } catch (_) {}
  }

  Map<String, dynamic> _unwrapResponseMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;
    }
    return {};
  }

  void _applyRemoteServicesAndArea(dynamic servicesRaw, dynamic areaRaw) {
    final servicesMap = _unwrapResponseMap(servicesRaw);
    final areaMap = _unwrapResponseMap(areaRaw);
    if (servicesMap.isEmpty && areaMap.isEmpty) return;

    setState(() {
      if (servicesMap['serviceStates'] is Map) {
        final map = Map<String, dynamic>.from(servicesMap['serviceStates']);
        map.forEach((k, v) {
          if (_serviceStates.containsKey(k) && v is bool) {
            _serviceStates[k] = v;
          }
        });
      } else if (servicesMap['services'] is List) {
        final activeNames = <String>{};
        for (final item in servicesMap['services'] as List) {
          if (item is String) {
            activeNames.add(item);
          } else if (item is Map) {
            final name = item['name']?.toString() ?? item['title']?.toString();
            final enabled = item['enabled'] ?? item['active'] ?? true;
            if (name != null && enabled == true) {
              activeNames.add(name);
            }
          }
        }
        if (activeNames.isNotEmpty) {
          for (final key in _serviceStates.keys.toList()) {
            _serviceStates[key] = activeNames.contains(key);
          }
        }
      }

      final desc = servicesMap['plumbingDescription'] ?? servicesMap['description'];
      if (desc is String && desc.isNotEmpty) {
        _plumbingDescriptionController.text = desc;
      }

      final areasRaw =
          areaMap['coverageAreas'] ?? areaMap['areas'] ?? areaMap['postcodes'];
      if (areasRaw is List) {
        _coverageAreas
          ..clear()
          ..addAll(areasRaw.map((e) => e.toString()));
      }

      final region = areaMap['selectedRegion'] ?? areaMap['region'];
      if (region is String && _regionOptions.contains(region)) {
        _selectedRegion = region;
      }

      final emergency =
          areaMap['isEmergencyAvailable'] ?? areaMap['emergencyAvailable'];
      if (emergency is bool) {
        _isEmergencyAvailable = emergency;
      }

      if (areaMap['openingHour'] is int && areaMap['openingMinute'] is int) {
        _openingTime = TimeOfDay(
          hour: areaMap['openingHour'] as int,
          minute: areaMap['openingMinute'] as int,
        );
      }
      if (areaMap['closingHour'] is int && areaMap['closingMinute'] is int) {
        _closingTime = TimeOfDay(
          hour: areaMap['closingHour'] as int,
          minute: areaMap['closingMinute'] as int,
        );
      }

      if (areaMap['notes'] is String) {
        _notesController.text = areaMap['notes'] as String;
      }
      _isDirty = false;
    });
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted && info.version.isNotEmpty) {
        setState(() {
          _versionString =
              'Version ${info.version} (Build ${info.buildNumber})';
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _plumbingDescriptionController.dispose();
    _cityPostcodeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<bool> _handlePopScope() async {
    if (!_isDirty) return true;

    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Discard Changes?',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: const Color(0xFF0F172A),
          ),
        ),
        content: Text(
          'You have unsaved changes. Are you sure you want to discard them and return to Profile?',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFF64748B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Keep Editing',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
          ElevatedButton(
            key: const Key('provider_services_confirm_discard_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Discard',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );

    return discard ?? false;
  }

  void _addCoverageArea() {
    final text = _cityPostcodeController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter a postcode or city.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFE11D48),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final isDuplicate =
        _coverageAreas.any((area) => area.toLowerCase() == text.toLowerCase());
    if (isDuplicate) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Location already added to coverage areas.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFE11D48),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() {
      _coverageAreas.add(text);
      _cityPostcodeController.clear();
      _isDirty = true;
    });
  }

  void _removeCoverageArea(int index) {
    if (index >= 0 && index < _coverageAreas.length) {
      setState(() {
        _coverageAreas.removeAt(index);
        _isDirty = true;
      });
    }
  }

  Future<void> _showOperatingHoursDialog() async {
    TimeOfDay selectedOpening = _openingTime;
    TimeOfDay selectedClosing = _closingTime;
    String? dialogError;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              key: const Key('provider_hours_dialog'),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              title: Text(
                'Edit Operating Hours',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: const Color(0xFF0F172A),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select provider daily operational schedule:',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Opening Time Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Opening Time:',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      OutlinedButton(
                        key: const Key('provider_btn_pick_opening_time'),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: selectedOpening,
                          );
                          if (picked != null) {
                            setDialogState(() {
                              selectedOpening = picked;
                              dialogError = null;
                            });
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF0F766E)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          _formatTime(selectedOpening),
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F766E),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Closing Time Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Closing Time:',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      OutlinedButton(
                        key: const Key('provider_btn_pick_closing_time'),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: selectedClosing,
                          );
                          if (picked != null) {
                            setDialogState(() {
                              selectedClosing = picked;
                              dialogError = null;
                            });
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF0F766E)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          _formatTime(selectedClosing),
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F766E),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Validation Error
                  if (dialogError != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      dialogError!,
                      key: const Key('provider_hours_dialog_error'),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFE11D48),
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
                ElevatedButton(
                  key: const Key('provider_btn_save_hours_dialog'),
                  onPressed: () {
                    // Validate that closing time is strictly after opening time
                    final openingMinutes =
                        selectedOpening.hour * 60 + selectedOpening.minute;
                    final closingMinutes =
                        selectedClosing.hour * 60 + selectedClosing.minute;

                    if (closingMinutes <= openingMinutes) {
                      setDialogState(() {
                        dialogError =
                            'Closing time must be after opening time.';
                      });
                      return;
                    }

                    setState(() {
                      _openingTime = selectedOpening;
                      _closingTime = selectedClosing;
                      _isDirty = true;
                    });
                    Navigator.of(ctx).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Apply',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _handleSave() async {
    if (_isLoading) return;

    // Validate: At least one service must be active
    final hasActiveService = _serviceStates.values.any((active) => active);
    if (!hasActiveService) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enable at least one service offered.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFE11D48),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = {
        'serviceStates': _serviceStates,
        'plumbingDescription': _plumbingDescriptionController.text.trim(),
        'coverageAreas': _coverageAreas,
        'selectedRegion': _selectedRegion,
        'isEmergencyAvailable': _isEmergencyAvailable,
        'openingHour': _openingTime.hour,
        'openingMinute': _openingTime.minute,
        'closingHour': _closingTime.hour,
        'closingMinute': _closingTime.minute,
        'notes': _notesController.text.trim(),
      };

      final token = await SharedPreferencesHelper.getToken();
      if ((token != null && token.isNotEmpty) || widget.apiService != null) {
        try {
          final activeServices = _serviceStates.entries
              .where((e) => e.value)
              .map((e) => e.key)
              .toList();
          await Future.wait([
            _apiService.updateServices({
              'serviceStates': _serviceStates,
              'services': activeServices,
              'plumbingDescription': _plumbingDescriptionController.text.trim(),
            }),
            _apiService.updateServiceArea({
              'coverageAreas': _coverageAreas,
              'selectedRegion': _selectedRegion,
              'isEmergencyAvailable': _isEmergencyAvailable,
              'openingTime': _formatTime(_openingTime),
              'closingTime': _formatTime(_closingTime),
              'openingHour': _openingTime.hour,
              'openingMinute': _openingTime.minute,
              'closingHour': _closingTime.hour,
              'closingMinute': _closingTime.minute,
              'notes': _notesController.text.trim(),
            }),
          ]);
        } on ApiException catch (apiErr) {
          if (!mounted) return;
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                apiErr.message,
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
              ),
              backgroundColor: const Color(0xFFE11D48),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
          return;
        } catch (_) {
          // Offline fallback: proceed to local cache persistence below
        }
      }

      // Persist in isolated Provider storage
      await SharedPreferencesHelper.saveProviderServicesCoverage(data);

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isDirty = false;
      });

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Services & coverage saved successfully.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFF0F766E),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to save changes. Please try again.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: const Color(0xFFE11D48),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _handlePopScope();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: const Key('provider_services_coverage_screen'),
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: _buildAppBar(),
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Services Offered Section
              _buildSectionHeader('SERVICES OFFERED'),
              const SizedBox(height: 10),
              _buildServicesOfferedCard(),
              const SizedBox(height: 24),

              // 2. Service Coverage Section
              _buildSectionHeader('SERVICE COVERAGE'),
              const SizedBox(height: 10),
              _buildServiceCoverageCard(),
              const SizedBox(height: 24),

              // 3. Additional Details Section
              _buildSectionHeader('ADDITIONAL DETAILS'),
              const SizedBox(height: 10),
              _buildAdditionalDetailsCard(),
              const SizedBox(height: 28),

              // 4. Action Buttons (Save Changes & Cancel)
              _buildActionButtons(),
              const SizedBox(height: 28),

              // 5. Managed By & Version Footer
              _buildFooter(),
              const SizedBox(height: 16),
            ],
          ),
        ),
        bottomNavigationBar: const ProviderBottomNavWidget(
          currentIndex: 4, // Profile tab is active
        ),
      ),
    );
  }

  // ── APP BAR ──
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        key: const Key('provider_services_back_button'),
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: Color(0xFF0F766E),
          size: 24,
        ),
        onPressed: () async {
          final shouldPop = await _handlePopScope();
          if (shouldPop && mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
      title: Text(
        'Services & Coverage',
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0F172A),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextButton(
            key: const Key('provider_services_header_save_button'),
            onPressed: _isLoading ? null : _handleSave,
            child: Text(
              'Save',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F766E),
              ),
            ),
          ),
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(
          height: 1,
          thickness: 1,
          color: Color(0xFFF1F5F9),
        ),
      ),
    );
  }

  // ── SECTION HEADER ──
  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF64748B),
        letterSpacing: 0.8,
      ),
    );
  }

  // ── CARD CONTAINER ──
  Widget _buildCardContainer({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  // ── 1. SERVICES OFFERED CARD ──
  Widget _buildServicesOfferedCard() {
    return _buildCardContainer(
      children: [
        // Service 1: Plumbing
        _buildServiceRow(
          key: const Key('provider_service_plumbing'),
          switchKey: const Key('provider_service_switch_plumbing'),
          icon: Icons.water_drop_outlined,
          name: 'Plumbing',
          isEnabled: _serviceStates['Plumbing'] ?? false,
          onChanged: (val) {
            setState(() {
              _serviceStates['Plumbing'] = val;
              _isDirty = true;
            });
          },
        ),

        // Service Description textarea for Plumbing (matches screenshot 1)
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            'Service Description',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          key: const Key('provider_service_desc_plumbing'),
          controller: _plumbingDescriptionController,
          maxLines: 3,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF1E293B),
            height: 1.4,
          ),
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFF0F766E), width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Service 2: Electrical
        _buildServiceRow(
          key: const Key('provider_service_electrical'),
          switchKey: const Key('provider_service_switch_electrical'),
          icon: Icons.bolt_rounded,
          name: 'Electrical',
          isEnabled: _serviceStates['Electrical'] ?? false,
          onChanged: (val) {
            setState(() {
              _serviceStates['Electrical'] = val;
              _isDirty = true;
            });
          },
        ),
        const SizedBox(height: 18),

        // Service 3: HVAC & Air Conditioning
        _buildServiceRow(
          key: const Key('provider_service_hvac'),
          switchKey: const Key('provider_service_switch_hvac'),
          icon: Icons.ac_unit_rounded,
          name: 'HVAC & Air Conditioning',
          isEnabled: _serviceStates['HVAC & Air Conditioning'] ?? false,
          onChanged: (val) {
            setState(() {
              _serviceStates['HVAC & Air Conditioning'] = val;
              _isDirty = true;
            });
          },
        ),

        // Expandable 5 More Services
        if (_isMoreServicesExpanded) ...[
          const SizedBox(height: 18),
          _buildServiceRow(
            key: const Key('provider_service_carpentry'),
            switchKey: const Key('provider_service_switch_carpentry'),
            icon: Icons.carpenter_rounded,
            name: 'Carpentry & Joinery',
            isEnabled: _serviceStates['Carpentry & Joinery'] ?? false,
            onChanged: (val) {
              setState(() {
                _serviceStates['Carpentry & Joinery'] = val;
                _isDirty = true;
              });
            },
          ),
          const SizedBox(height: 18),
          _buildServiceRow(
            key: const Key('provider_service_painting'),
            switchKey: const Key('provider_service_switch_painting'),
            icon: Icons.format_paint_rounded,
            name: 'Painting & Decorating',
            isEnabled: _serviceStates['Painting & Decorating'] ?? false,
            onChanged: (val) {
              setState(() {
                _serviceStates['Painting & Decorating'] = val;
                _isDirty = true;
              });
            },
          ),
          const SizedBox(height: 18),
          _buildServiceRow(
            key: const Key('provider_service_roofing'),
            switchKey: const Key('provider_service_switch_roofing'),
            icon: Icons.roofing_rounded,
            name: 'Roofing & Guttering',
            isEnabled: _serviceStates['Roofing & Guttering'] ?? false,
            onChanged: (val) {
              setState(() {
                _serviceStates['Roofing & Guttering'] = val;
                _isDirty = true;
              });
            },
          ),
          const SizedBox(height: 18),
          _buildServiceRow(
            key: const Key('provider_service_cleaning'),
            switchKey: const Key('provider_service_switch_cleaning'),
            icon: Icons.cleaning_services_rounded,
            name: 'Cleaning & Janitorial',
            isEnabled: _serviceStates['Cleaning & Janitorial'] ?? false,
            onChanged: (val) {
              setState(() {
                _serviceStates['Cleaning & Janitorial'] = val;
                _isDirty = true;
              });
            },
          ),
          const SizedBox(height: 18),
          _buildServiceRow(
            key: const Key('provider_service_security'),
            switchKey: const Key('provider_service_switch_security'),
            icon: Icons.security_rounded,
            name: 'Security & Fire Safety',
            isEnabled: _serviceStates['Security & Fire Safety'] ?? false,
            onChanged: (val) {
              setState(() {
                _serviceStates['Security & Fire Safety'] = val;
                _isDirty = true;
              });
            },
          ),
        ],

        const SizedBox(height: 18),
        Center(
          child: TextButton.icon(
            key: const Key('provider_btn_toggle_more_services'),
            onPressed: () {
              setState(() {
                _isMoreServicesExpanded = !_isMoreServicesExpanded;
              });
            },
            icon: Icon(
              _isMoreServicesExpanded
                  ? Icons.remove_circle_rounded
                  : Icons.add_circle_rounded,
              color: const Color(0xFF0F766E),
              size: 20,
            ),
            label: Text(
              _isMoreServicesExpanded
                  ? 'Show Less Services'
                  : 'Show 5 More Services',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F766E),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceRow({
    required Key key,
    required Key switchKey,
    required IconData icon,
    required String name,
    required bool isEnabled,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      key: key,
      children: [
        // Teal Rounded Icon Box
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFE6F7F5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Icon(
              icon,
              color: const Color(0xFF0F766E),
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 14),

        // Service Name
        Expanded(
          child: Text(
            name,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0F172A),
            ),
          ),
        ),

        // Switch Toggle
        Switch(
          key: switchKey,
          value: isEnabled,
          activeColor: const Color(0xFF0F766E),
          activeTrackColor: const Color(0xFF0F766E).withValues(alpha: 0.3),
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: const Color(0xFFCBD5E1),
          onChanged: onChanged,
        ),
      ],
    );
  }

  // ── 2. SERVICE COVERAGE CARD ──
  Widget _buildServiceCoverageCard() {
    return _buildCardContainer(
      children: [
        // Active Coverage Areas Label
        Text(
          'Active Coverage Areas',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 10),

        // Chips Wrap
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_coverageAreas.length, (index) {
            final area = _coverageAreas[index];
            return Container(
              key: Key('provider_chip_coverage_$index'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    area,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    key: Key('provider_chip_remove_$index'),
                    onTap: () => _removeCoverageArea(index),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 18),

        // Region / County Dropdown
        Text(
          'Region / County',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              key: const Key('provider_dropdown_region'),
              value: _selectedRegion,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF64748B),
                size: 22,
              ),
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _selectedRegion == 'Select Region'
                    ? const Color(0xFF64748B)
                    : const Color(0xFF0F172A),
              ),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedRegion = newValue;
                    _isDirty = true;
                  });
                }
              },
              items: _regionOptions
                  .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // City / Postcode Input + Add Button
        Text(
          'City / Postcode',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                key: const Key('provider_input_city_postcode'),
                controller: _cityPostcodeController,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  hintText: 'Enter postcode or city',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF94A3B8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 13),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: Color(0xFF0F766E), width: 1.5),
                  ),
                ),
                onFieldSubmitted: (_) => _addCoverageArea(),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                key: const Key('provider_btn_add_location'),
                onPressed: _addCoverageArea,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Add',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── 3. ADDITIONAL DETAILS CARD ──
  Widget _buildAdditionalDetailsCard() {
    return _buildCardContainer(
      children: [
        // Emergency Services Switch Row
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Emergency Services',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Available for 24/7 callouts',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              key: const Key('provider_switch_emergency_services'),
              value: _isEmergencyAvailable,
              activeColor: const Color(0xFF0F766E),
              activeTrackColor: const Color(0xFF0F766E).withValues(alpha: 0.3),
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFCBD5E1),
              onChanged: (val) {
                setState(() {
                  _isEmergencyAvailable = val;
                  _isDirty = true;
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Standard Operating Hours
        Text(
          'Standard Operating Hours',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                color: Color(0xFF94A3B8),
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                '${_formatTime(_openingTime)} - ${_formatTime(_closingTime)}',
                key: const Key('provider_operating_hours_display'),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              GestureDetector(
                key: const Key('provider_btn_edit_hours'),
                onTap: _showOperatingHoursDialog,
                child: Text(
                  'Edit',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F766E),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Provider Notes (Optional)
        Text(
          'Provider Notes (Optional)',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          key: const Key('provider_input_notes'),
          controller: _notesController,
          maxLines: 4,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF1E293B),
            height: 1.4,
          ),
          decoration: InputDecoration(
            hintText: 'Enter any specific requirements or notes...',
            hintStyle: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF94A3B8),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFF0F766E), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  // ── ACTION BUTTONS ──
  Widget _buildActionButtons() {
    return Column(
      children: [
        // 1. Save Changes Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const Key('provider_btn_save_changes'),
            onPressed: _isLoading ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Save Changes',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),

        // 2. Cancel Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            key: const Key('provider_btn_cancel'),
            onPressed: () async {
              final shouldPop = await _handlePopScope();
              if (shouldPop && mounted) {
                Navigator.of(context).pop();
              }
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F766E),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── FOOTER ──
  Widget _buildFooter() {
    return Center(
      child: Column(
        key: const Key('provider_services_coverage_footer'),
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: Color(0xFF94A3B8),
              size: 26,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Securely managed by Versal Axis',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _versionString,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}

