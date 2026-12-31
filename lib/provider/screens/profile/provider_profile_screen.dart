import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../repositories/provider_profile_repository.dart';

import '../../../shared/api/api_interceptor.dart';
import '../../../shared/utils/shared_preferences_helper.dart';
import '../auth/provider_login_screen.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import 'provider_company_information_screen.dart';
import 'provider_services_coverage_screen.dart';
import 'bank_payout/provider_bank_payout_screen.dart';
import 'provider_general_settings_screen.dart';
import 'provider_help_support_screen.dart';
import 'provider_reviews_screen.dart';
import '../../utils/provider_verification_progress_calculator.dart';

/// Provider Profile Screen matching the UI reference screenshot.
/// Features Company Information card, Company Management, Settings & Finance,
/// prominent Logout button, security footer, and 4-tab Provider bottom navigation.
class ProviderProfileScreen extends StatefulWidget {
  final Future<String?> Function(ImageSource source)? imagePickerOverride;
  final IProviderProfileRepository? profileRepository;

  const ProviderProfileScreen({
    super.key,
    this.imagePickerOverride,
    this.profileRepository,
  });

  @override
  State<ProviderProfileScreen> createState() => _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> {
  // Provider Company & Contact Info (defaults matching reference screenshot)
  String _companyName = 'Versal Care Solutions';
  String _contactPerson = 'Alex Thompson';
  String _email = 'contact@versalcare.com';
  String _phone = '+44 20 7123 4567';
  bool _isVerified = true;
  String? _avatarPath;

  // App version for footer
  String _versionString = 'Version 2.4.0 (Build 856)';
  int _verificationPercentage = 0;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _loadAppVersion();
  }

  Future<void> _loadProfileData() async {
    try {
      final name = await SharedPreferencesHelper.getUserName();
      final email = await SharedPreferencesHelper.getUserEmail();
      final contact = await SharedPreferencesHelper.getProviderContactPerson();
      final phone = await SharedPreferencesHelper.getProviderPhone();
      final userInfoRaw = await SharedPreferencesHelper.getUserInfo();
      final prefs = await SharedPreferences.getInstance();
      final savedAvatar = prefs.getString('provider_avatar_path');
      if (mounted && savedAvatar != null && savedAvatar.isNotEmpty) {
        setState(() => _avatarPath = savedAvatar);
      }
      bool isBackendVerified = false;

      if (userInfoRaw != null && userInfoRaw.isNotEmpty) {
        try {
          final data = jsonDecode(userInfoRaw);
          if (data is Map<String, dynamic>) {
            if (data['isVerified'] == true || data['verified'] == true) {
              isBackendVerified = true;
            }
          }
        } catch (_) {}
      }

      final draftMap =
          await SharedPreferencesHelper.getProviderVerificationDraft();
      final effectiveDraft =
          await ProviderVerificationProgressCalculator.loadEffectiveDraft();
      final report = ProviderVerificationProgressCalculator.calculateReport(
        effectiveDraft,
        isBackendVerified: isBackendVerified,
      );
      int effectivePercent = report.percentage;

      if (userInfoRaw != null && userInfoRaw.isNotEmpty) {
        try {
          final data = jsonDecode(userInfoRaw);
          if (data is Map<String, dynamic>) {
            if (data['companyName'] is String && (data['companyName'] as String).isNotEmpty) {
              _companyName = data['companyName'] as String;
            }
            final contactName = data['contactPerson'] ?? data['fullName'] ?? data['contactName'];
            if (contactName is String && contactName.isNotEmpty) {
              _contactPerson = contactName;
            }
            final userPhone = data['phone'] ?? data['phoneNumber'];
            if (userPhone is String && userPhone.isNotEmpty) {
              _phone = userPhone;
            }
            if (data['isVerified'] is bool) {
              _isVerified = data['isVerified'] as bool;
            } else if (data['verified'] is bool) {
              _isVerified = data['verified'] as bool;
            }
            if ((draftMap == null ||
                    draftMap.isEmpty ||
                    ProviderVerificationProgressCalculator.isDraftEmpty(
                        effectiveDraft)) &&
                data['completionPercentage'] is int) {
              effectivePercent = data['completionPercentage'] as int;
            }
          }
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          if (name != null && name.trim().isNotEmpty) {
            _companyName = name.trim();
          }
          if (email != null && email.trim().isNotEmpty) {
            _email = email.trim();
          }
          if (contact != null && contact.trim().isNotEmpty) {
            _contactPerson = contact.trim();
          }
          if (phone != null && phone.trim().isNotEmpty) {
            _phone = phone.trim();
          }
          _verificationPercentage = effectivePercent;
        });
      }

      // Sync latest profile fields from GET /api/provider/profile when authenticated or injected
      final token = await SharedPreferencesHelper.getToken();
      if ((token != null && token.isNotEmpty) ||
          widget.profileRepository != null) {
        try {
          final repo = widget.profileRepository ?? ProviderProfileRepository();
          final remoteRaw = await repo.getProfile();
          final remote = remoteRaw['provider'] is Map<String, dynamic>
              ? remoteRaw['provider'] as Map<String, dynamic>
              : remoteRaw;
          if (remote.isNotEmpty && mounted) {
            setState(() {
              final rName = remote['companyName'] ?? remote['name'];
              if (rName is String && rName.trim().isNotEmpty) {
                _companyName = rName.trim();
              }
              final rContact =
                  remote['contactPerson'] ??
                  remote['fullName'] ??
                  remote['contactName'];
              if (rContact is String && rContact.trim().isNotEmpty) {
                _contactPerson = rContact.trim();
              }
              final rEmail = remote['email'] ?? remote['businessEmail'];
              if (rEmail is String && rEmail.trim().isNotEmpty) {
                _email = rEmail.trim();
              }
              final rPhone = remote['phone'] ?? remote['phoneNumber'];
              if (rPhone is String && rPhone.trim().isNotEmpty) {
                _phone = rPhone.trim();
              }
              if (remote['isVerified'] is bool) {
                _isVerified = remote['isVerified'] as bool;
              } else if (remote['verified'] is bool) {
                _isVerified = remote['verified'] as bool;
              }
              final rAvatar = remote['avatarUrl'] ?? remote['avatar'];
              if (rAvatar is String && rAvatar.trim().isNotEmpty) {
                _avatarPath = rAvatar.trim();
              }
              if (remote['completionPercentage'] is int &&
                  (draftMap == null || draftMap.isEmpty)) {
                _verificationPercentage = remote['completionPercentage'] as int;
              }
            });
          }
        } catch (_) {}
      }
    } catch (_) {}
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted && info.version.isNotEmpty) {
        setState(() {
          _versionString = 'Version ${info.version} (Build ${info.buildNumber})';
        });
      }
    } catch (_) {
      // Keep reference fallback
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Log Out',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: const Color(0xFF0F172A),
          ),
        ),
        content: Text(
          'Are you sure you want to log out of your provider account?',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFF64748B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
          ElevatedButton(
            key: const Key('provider_profile_confirm_logout_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Log Out',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Clear ONLY Provider session data; never corrupt Domestic or Commercial sessions
      await SharedPreferencesHelper.clearProviderDemoSession();
      await SharedPreferencesHelper.removeToken();
      ApiInterceptor.resetSessionGuard();

      if (!mounted) return;
      // Navigate to ProviderLoginScreen and remove all previous routes from stack
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ProviderLoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('provider_profile_screen'),
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Company Information Card
            _buildCompanyInfoCard(),
            const SizedBox(height: 24),

            // Company Management Section
            _buildSectionHeader('COMPANY MANAGEMENT'),
            const SizedBox(height: 10),
            _buildCompanyManagementCard(),
            const SizedBox(height: 24),

            // Settings & Finance Section
            _buildSectionHeader('SETTINGS & FINANCE'),
            const SizedBox(height: 10),
            _buildSettingsFinanceCard(),
            const SizedBox(height: 24),

            // Logout Button
            _buildLogoutButton(),
            const SizedBox(height: 28),

            // Managed By & Version Footer
            _buildFooter(),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: const ProviderBottomNavWidget(
        currentIndex: 4, // Profile tab is active
      ),
    );
  }

  // ── APP BAR ──
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      title: Text(
        'Profile',
        style: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0F172A),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextButton(
            key: const Key('provider_profile_edit_button'),
            onPressed: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (_) => const ProviderCompanyInformationScreen(
                        initialEditMode: true,
                      ),
                    ),
                  )
                  .then((_) => _loadProfileData());
            },
            child: Text(
              'Edit Profile',
              style: GoogleFonts.poppins(
                fontSize: 14,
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

  // ── COMPANY INFORMATION CARD ──
  Widget _buildCompanyInfoCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Company Avatar with Camera Badge
              _buildCompanyAvatarWithCamera(),
              const SizedBox(width: 16),

              // Company Name, Contact Person, Verified Badge
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _companyName,
                      key: const Key('provider_profile_company_name'),
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _contactPerson,
                      key: const Key('provider_profile_contact_person'),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildVerificationBadge(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 14),

          // Email Row
          Row(
            children: [
              const Icon(
                Icons.mail_outline_rounded,
                size: 18,
                color: Color(0xFF0F766E),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _email,
                  key: const Key('provider_profile_email'),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Phone Row
          Row(
            children: [
              const Icon(
                Icons.phone_outlined,
                size: 18,
                color: Color(0xFF0F766E),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _phone,
                  key: const Key('provider_profile_phone'),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      String? pickedPath;
      if (widget.imagePickerOverride != null) {
        pickedPath = await widget.imagePickerOverride!(source);
      } else {
        final picked = await ImagePicker().pickImage(
          source: source,
          imageQuality: 85,
          maxWidth: 512,
        );
        pickedPath = picked?.path;
      }

      if (pickedPath != null && pickedPath.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('provider_avatar_path', pickedPath);
        if (mounted) {
          setState(() => _avatarPath = pickedPath);
        }
        try {
          await ProviderProfileRepository().uploadAvatar(pickedPath);
        } catch (e) {
          debugPrint('Avatar upload deferred/offline: $e');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update profile photo: $e')),
        );
      }
    }
  }

  void _showAvatarPickerSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Update Profile Photo',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                key: const Key('provider_profile_pick_gallery'),
                leading: const Icon(Icons.photo_library_outlined,
                    color: Color(0xFF0F766E)),
                title: Text('Choose from Gallery',
                    style: GoogleFonts.poppins(fontSize: 14)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickAvatar(ImageSource.gallery);
                },
              ),
              ListTile(
                key: const Key('provider_profile_pick_camera'),
                leading: const Icon(Icons.camera_alt_outlined,
                    color: Color(0xFF0F766E)),
                title: Text('Take Photo',
                    style: GoogleFonts.poppins(fontSize: 14)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickAvatar(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── COMPANY AVATAR WITH CAMERA ──
  Widget _buildCompanyAvatarWithCamera() {
    return GestureDetector(
      key: const Key('provider_profile_avatar_button'),
      onTap: _showAvatarPickerSheet,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipOval(
              child: _avatarPath != null && _avatarPath!.startsWith('http')
                  ? Image.network(
                      _avatarPath!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Image.asset(
                            'assets/icon/app_icon.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFF0F766E),
                              child: const Icon(
                                Icons.business_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                          ),
                    )
                  : _avatarPath != null && File(_avatarPath!).existsSync()
                      ? Image.file(
                          File(_avatarPath!),
                          fit: BoxFit.cover,
                        )
                      : Image.asset(
                          'assets/icon/app_icon.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: const Color(0xFF0F766E),
                                child: const Icon(
                                  Icons.business_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                        ),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: GestureDetector(
              key: const Key('provider_profile_camera_button'),
              onTap: _showAvatarPickerSheet,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F766E),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── VERIFICATION BADGE ──
  Widget _buildVerificationBadge() {
    if (_isVerified) {
      return Container(
        key: const Key('provider_profile_verified_badge'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFA7F3D0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              size: 13,
              color: Color(0xFF059669),
            ),
            const SizedBox(width: 4),
            Text(
              'VERIFIED',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF059669),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        key: const Key('provider_profile_verified_badge'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.schedule_rounded,
              size: 13,
              color: Color(0xFFD97706),
            ),
            const SizedBox(width: 4),
            Text(
              'PENDING VERIFICATION',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFD97706),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    }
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

  // ── COMPANY MANAGEMENT CARD ──
  Widget _buildCompanyManagementCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuItem(
            key: const Key('provider_menu_company_info'),
            icon: Icons.person_outline_rounded,
            title: 'Company Information',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProviderCompanyInformationScreen(),
                ),
              ).then((_) => _loadProfileData());
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          _buildMenuItem(
            key: const Key('provider_menu_services_coverage'),
            icon: Icons.store_mall_directory_outlined,
            title: 'Services & Coverage',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProviderServicesCoverageScreen(),
                ),
              ).then((_) => _loadProfileData());
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          _buildMenuItem(
            key: const Key('provider_menu_documents_verification'),
            icon: Icons.assignment_turned_in_outlined,
            title: 'Documents & Verification',
            subtitle: 'Verification progress: $_verificationPercentage%',
            onTap: () async {
              final draft =
                  await ProviderVerificationProgressCalculator.loadEffectiveDraft();
              final targetScreen =
                  ProviderVerificationProgressCalculator.getResumeScreen(draft);
              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => targetScreen,
                ),
              ).then((_) => _loadProfileData());
            },
          ),
        ],
      ),
    );
  }

  // ── SETTINGS & FINANCE CARD ──
  Widget _buildSettingsFinanceCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuItem(
            key: const Key('provider_menu_bank_payout'),
            icon: Icons.account_balance_outlined,
            title: 'Bank & Payout Settings',
            subtitle: 'Manage bank accounts and payments',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProviderBankPayoutScreen(),
                ),
              );
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          _buildMenuItem(
            key: const Key('provider_menu_general_settings'),
            icon: Icons.shield_outlined,
            title: 'General Settings',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProviderGeneralSettingsScreen(),
                ),
              );
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          _buildMenuItem(
            key: const Key('provider_menu_reviews'),
            icon: Icons.star_outline_rounded,
            title: 'Reviews & Ratings',
            subtitle: 'View client feedback and post replies',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProviderReviewsScreen(),
                ),
              );
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          _buildMenuItem(
            key: const Key('provider_menu_help_support'),
            icon: Icons.help_outline_rounded,
            title: 'Help & Support',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProviderHelpSupportScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── MENU ITEM TILE ──
  Widget _buildMenuItem({
    required Key key,
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Teal Icon Box
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFE6F7F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: const Color(0xFF0F766E),
                  size: 21,
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Title & optional Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Chevron Right Arrow
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF94A3B8),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // ── LOGOUT BUTTON ──
  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        key: const Key('provider_profile_logout_button'),
        onPressed: _handleLogout,
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFFFF1F2),
          side: const BorderSide(color: Color(0xFFFECDD3), width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.logout_rounded,
              color: Color(0xFFE11D48),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Logout',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFE11D48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── FOOTER ──
  Widget _buildFooter() {
    return Center(
      child: Column(
        key: const Key('provider_profile_footer'),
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
