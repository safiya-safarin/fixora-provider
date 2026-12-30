import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../shared/api/api_exception.dart';
import '../../../shared/api/api_interceptor.dart';
import '../../../shared/constants/support_config.dart';
import '../../../shared/utils/shared_preferences_helper.dart';
import '../../api/provider_api_service.dart';
import '../auth/provider_login_screen.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import 'provider_company_information_screen.dart';
import 'provider_services_coverage_screen.dart';

/// Provider General Settings Screen matching both reference screenshots.
/// Features Pale green background, Account, Notifications, App Preferences,
/// Company Preferences, Legal & Information, Contact Support, and Logout actions.
class ProviderGeneralSettingsScreen extends StatefulWidget {
  final ProviderApiService? apiService;

  const ProviderGeneralSettingsScreen({super.key, this.apiService});

  @override
  State<ProviderGeneralSettingsScreen> createState() =>
      _ProviderGeneralSettingsScreenState();
}

class _ProviderGeneralSettingsScreenState
    extends State<ProviderGeneralSettingsScreen> {
  // ── SEARCH STATE ──
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // ── NOTIFICATION TOGGLE PREFERENCES ──
  bool _jobRequestNotifs = true;
  bool _jobUpdatesNotifs = true;
  bool _paymentNotifs = true;
  bool _emailNotifs = false;
  bool _pushNotifs = true;

  // ── APP PREFERENCES ──
  String _selectedLanguage = 'English (UK)';
  String _selectedCurrency = 'GBP (£)';
  String _selectedTimezone = 'Europe/London';
  String _selectedDateFormat = 'DD/MM/YYYY';

  // ── APP VERSION ──
  String _appVersion = '1.0.0';
  late final ProviderApiService _apiService;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ProviderApiService();
    _loadPreferences();
    _loadAppVersion();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    try {
      final jobReq = await SharedPreferencesHelper.getProviderNotificationSetting(
          SharedPreferencesHelper.providerJobRequestNotifsKey,
          defaultValue: true);
      final jobUpd = await SharedPreferencesHelper.getProviderNotificationSetting(
          SharedPreferencesHelper.providerJobUpdatesNotifsKey,
          defaultValue: true);
      final payNot = await SharedPreferencesHelper.getProviderNotificationSetting(
          SharedPreferencesHelper.providerPaymentNotifsKey,
          defaultValue: true);
      final emailNot = await SharedPreferencesHelper.getProviderNotificationSetting(
          SharedPreferencesHelper.providerEmailNotifsKey,
          defaultValue: false);
      final pushNot = await SharedPreferencesHelper.getProviderNotificationSetting(
          SharedPreferencesHelper.providerPushNotifsKey,
          defaultValue: true);

      final lang = await SharedPreferencesHelper.getProviderAppPreference(
          SharedPreferencesHelper.providerLanguageKey,
          defaultValue: 'English (UK)');
      final curr = await SharedPreferencesHelper.getProviderAppPreference(
          SharedPreferencesHelper.providerCurrencyKey,
          defaultValue: 'GBP (£)');
      final tz = await SharedPreferencesHelper.getProviderAppPreference(
          SharedPreferencesHelper.providerTimezoneKey,
          defaultValue: 'Europe/London');
      final df = await SharedPreferencesHelper.getProviderAppPreference(
          SharedPreferencesHelper.providerDateFormatKey,
          defaultValue: 'DD/MM/YYYY');

      if (mounted) {
        setState(() {
          _jobRequestNotifs = jobReq;
          _jobUpdatesNotifs = jobUpd;
          _paymentNotifs = payNot;
          _emailNotifs = emailNot;
          _pushNotifs = pushNot;

          _selectedLanguage = lang;
          _selectedCurrency = curr;
          _selectedTimezone = tz;
          _selectedDateFormat = df;
        });
      }

      final token = await SharedPreferencesHelper.getToken();
      if ((token != null && token.isNotEmpty) || widget.apiService != null) {
        final raw = await _apiService.getSettings();
        final data = (raw is Map<String, dynamic> &&
                raw['data'] is Map<String, dynamic>)
            ? raw['data'] as Map<String, dynamic>
            : (raw is Map<String, dynamic> ? raw : <String, dynamic>{});
        if (data.isNotEmpty && mounted) {
          setState(() {
            if (data['jobRequestNotifs'] is bool) {
              _jobRequestNotifs = data['jobRequestNotifs'] as bool;
            }
            if (data['jobUpdatesNotifs'] is bool) {
              _jobUpdatesNotifs = data['jobUpdatesNotifs'] as bool;
            }
            if (data['paymentNotifs'] is bool) {
              _paymentNotifs = data['paymentNotifs'] as bool;
            }
            if (data['emailNotifs'] is bool) {
              _emailNotifs = data['emailNotifs'] as bool;
            }
            if (data['pushNotifs'] is bool) {
              _pushNotifs = data['pushNotifs'] as bool;
            }
            if (data['language'] is String &&
                (data['language'] as String).isNotEmpty) {
              _selectedLanguage = data['language'] as String;
            }
            if (data['currency'] is String &&
                (data['currency'] as String).isNotEmpty) {
              _selectedCurrency = data['currency'] as String;
            }
            if (data['timezone'] is String &&
                (data['timezone'] as String).isNotEmpty) {
              _selectedTimezone = data['timezone'] as String;
            }
            if (data['dateFormat'] is String &&
                (data['dateFormat'] as String).isNotEmpty) {
              _selectedDateFormat = data['dateFormat'] as String;
            }
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _syncRemoteSettings() async {
    try {
      final token = await SharedPreferencesHelper.getToken();
      if ((token == null || token.isEmpty) && widget.apiService == null) {
        return;
      }
      await _apiService.updateSettings({
        'jobRequestNotifs': _jobRequestNotifs,
        'jobUpdatesNotifs': _jobUpdatesNotifs,
        'paymentNotifs': _paymentNotifs,
        'emailNotifs': _emailNotifs,
        'pushNotifs': _pushNotifs,
        'language': _selectedLanguage,
        'currency': _selectedCurrency,
        'timezone': _selectedTimezone,
        'dateFormat': _selectedDateFormat,
      });
    } catch (_) {
      // Keep local preference saved even if offline
    }
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted && info.version.isNotEmpty) {
        setState(() {
          _appVersion = info.version;
        });
      }
    } catch (_) {}
  }

  // ── NOTIFICATION TOGGLE HANDLERS ──
  Future<void> _setNotification(String key, bool value, Function(bool) update) async {
    setState(() => update(value));
    await SharedPreferencesHelper.saveProviderNotificationSetting(key, value);
    await _syncRemoteSettings();
  }

  // ── SELECTION DIALOG HELPER ──
  Future<void> _showSingleSelectDialog({
    required String title,
    required List<String> options,
    required String currentSelection,
    required Function(String) onSelected,
    required String prefKey,
  }) async {
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: const Color(0xFF0F172A),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((opt) {
            final isSelected = opt == currentSelection;
            return ListTile(
              title: Text(
                opt,
                style: GoogleFonts.poppins(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF0F766E) : const Color(0xFF334155),
                ),
              ),
              trailing: isSelected
                  ? const Icon(Icons.check_circle_rounded, color: Color(0xFF0F766E))
                  : null,
              onTap: () => Navigator.of(ctx).pop(opt),
            );
          }).toList(),
        ),
      ),
    );

    if (chosen != null && mounted) {
      setState(() => onSelected(chosen));
      await SharedPreferencesHelper.saveProviderAppPreference(prefKey, chosen);
      await _syncRemoteSettings();
    }
  }

  Future<void> _showChangePasswordDialog() async {
    final formKey = GlobalKey<FormState>();
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool isSaving = false;
    String? errorMsg;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'Change Password',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: const Color(0xFF0F172A),
            ),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    key: const Key('provider_current_password_field'),
                    controller: currentCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Current Password',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('provider_new_password_field'),
                    controller: newCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'New Password',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Minimum 6 characters'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('provider_confirm_password_field'),
                    controller: confirmCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirm Password',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v != newCtrl.text ? 'Passwords do not match' : null,
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      errorMsg!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: const Color(0xFFE11D48),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.of(ctx).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(color: const Color(0xFF64748B)),
              ),
            ),
            ElevatedButton(
              key: const Key('provider_submit_password_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() {
                        isSaving = true;
                        errorMsg = null;
                      });
                      try {
                        await _apiService.updatePassword({
                          'currentPassword': currentCtrl.text,
                          'newPassword': newCtrl.text,
                          'confirmPassword': confirmCtrl.text,
                        });
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Password updated successfully.',
                                style: GoogleFonts.poppins(color: Colors.white),
                              ),
                              backgroundColor: const Color(0xFF0F766E),
                            ),
                          );
                        }
                      } on ApiException catch (e) {
                        setDialogState(() {
                          isSaving = false;
                          errorMsg = e.message;
                        });
                      } catch (_) {
                        setDialogState(() {
                          isSaving = false;
                          errorMsg =
                              'Unable to update password. Please try again.';
                        });
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Update',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
    currentCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
  }

  // ── LOGOUT FLOW ──
  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('provider_settings_confirm_logout_dialog'),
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
            key: const Key('provider_btn_cancel_logout'),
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
            key: const Key('provider_btn_confirm_logout'),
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

    if (confirmed == true && mounted) {
      // Clear Provider session data and stored JWT token
      await SharedPreferencesHelper.clearProviderDemoSession();
      await SharedPreferencesHelper.removeToken();
      ApiInterceptor.resetSessionGuard();

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ProviderLoginScreen()),
          (route) => false,
        );
      }
    }
  }

  void _showInfoDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: const Color(0xFF0F172A),
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFF64748B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Close',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F766E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _matchesSearch(String text) {
    if (_searchQuery.isEmpty) return true;
    return text.toLowerCase().contains(_searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F3), // Pale light-green background from screenshots
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar when active
            if (_isSearching) ...[
              _buildSearchInput(),
              const SizedBox(height: 16),
            ],

            // 1. ACCOUNT SECTION
            if (_hasMatchingAccountItems()) ...[
              _buildSectionHeader('ACCOUNT', key: const Key('provider_section_account')),
              const SizedBox(height: 8),
              const Divider(
                key: Key('provider_account_heading_divider'),
                height: 1,
                thickness: 1,
                color: Color(0xFFE2E8F0),
              ),
              const SizedBox(height: 8),
              _buildAccountCard(),
              const SizedBox(height: 20),
            ],

            // 2. NOTIFICATIONS SECTION
            if (_hasMatchingNotificationItems()) ...[
              _buildSectionHeader('NOTIFICATIONS', key: const Key('provider_section_notifications')),
              const SizedBox(height: 8),
              _buildNotificationsCard(),
              const SizedBox(height: 20),
            ],

            // 3. APP PREFERENCES SECTION
            if (_hasMatchingAppPrefItems()) ...[
              _buildSectionHeader('APP PREFERENCES', key: const Key('provider_section_app_preferences')),
              const SizedBox(height: 8),
              _buildAppPreferencesCard(),
              const SizedBox(height: 20),
            ],

            // 4. COMPANY PREFERENCES SECTION
            if (_hasMatchingCompanyPrefItems()) ...[
              _buildSectionHeader('COMPANY PREFERENCES', key: const Key('provider_section_company_preferences')),
              const SizedBox(height: 8),
              _buildCompanyPreferencesCard(),
              const SizedBox(height: 20),
            ],

            // 5. LEGAL & INFORMATION SECTION
            if (_hasMatchingLegalItems()) ...[
              _buildSectionHeader('LEGAL & INFORMATION', key: const Key('provider_section_legal_info')),
              const SizedBox(height: 8),
              _buildLegalInfoCard(),
              const SizedBox(height: 24),
            ],

            // 6. BOTTOM ACTIONS (Contact Support & Logout)
            _buildBottomButtons(),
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
      backgroundColor: const Color(0xFFF4F8F3),
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Center(
          child: Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              key: const Key('provider_settings_back_button'),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: Color(0xFF0F172A),
                size: 20,
              ),
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
      title: Text(
        'General Settings',
        key: const Key('provider_settings_title'),
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0F172A),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: IconButton(
            key: const Key('provider_settings_search_button'),
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
              color: const Color(0xFF0F172A),
              size: 22,
            ),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _searchQuery = '';
                }
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        key: const Key('provider_settings_search_input'),
        controller: _searchController,
        autofocus: true,
        style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
        decoration: InputDecoration(
          hintText: 'Search settings...',
          hintStyle: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF94A3B8)),
          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF0F766E), size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {Key? key}) {
    return Text(
      title,
      key: key,
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF64748B),
        letterSpacing: 0.6,
      ),
    );
  }

  // ── 1. ACCOUNT CARD ──
  Widget _buildAccountCard() {
    final items = <Widget>[];

    if (_matchesSearch('Company Account')) {
      items.add(
        _buildNavTile(
          key: const Key('provider_item_company_account'),
          icon: Icons.apartment_rounded,
          title: 'Company Account',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProviderCompanyInformationScreen(),
              ),
            );
          },
        ),
      );
    }

    if (_matchesSearch('Account Security')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildNavTile(
          key: const Key('provider_item_account_security'),
          icon: Icons.shield_outlined,
          title: 'Account Security',
          onTap: () {
            _showInfoDialog('Account Security',
                'Your provider account is protected by Versal Axis security protocols with active encrypted session handling.');
          },
        ),
      );
    }

    if (_matchesSearch('Change Password')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildNavTile(
          key: const Key('provider_item_change_password'),
          icon: Icons.vpn_key_outlined,
          title: 'Change Password',
          onTap: _showChangePasswordDialog,
        ),
      );
    }

    if (_matchesSearch('Two-Factor Authentication')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildNavTile(
          key: const Key('provider_item_two_factor_auth'),
          icon: Icons.fingerprint_rounded,
          title: 'Two-Factor Authentication',
          onTap: () {
            _showInfoDialog('Two-Factor Authentication',
                'Two-Factor Authentication (2FA) is currently disabled. Backend MFA service integration is pending.');
          },
        ),
      );
    }

    if (_matchesSearch('Manage Login Sessions')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildNavTile(
          key: const Key('provider_item_manage_sessions'),
          icon: Icons.laptop_chromebook_rounded,
          title: 'Manage Login Sessions',
          onTap: () {
            _showInfoDialog('Manage Login Sessions',
                'Active Session: Current Device (Active).\nAdditional remote session management is pending backend session registry.');
          },
        ),
      );
    }

    return Container(
      key: const Key('provider_card_account'),
      decoration: _cardDecoration(),
      child: Column(children: items),
    );
  }

  bool _hasMatchingAccountItems() {
    return _matchesSearch('Company Account') ||
        _matchesSearch('Account Security') ||
        _matchesSearch('Change Password') ||
        _matchesSearch('Two-Factor Authentication') ||
        _matchesSearch('Manage Login Sessions');
  }

  // ── 2. NOTIFICATIONS CARD ──
  Widget _buildNotificationsCard() {
    final items = <Widget>[];

    if (_matchesSearch('Job Request Notifications')) {
      items.add(
        _buildSwitchTile(
          key: const Key('provider_row_job_requests'),
          switchKey: const Key('provider_switch_job_requests'),
          title: 'Job Request Notifications',
          value: _jobRequestNotifs,
          onChanged: (val) => _setNotification(
            SharedPreferencesHelper.providerJobRequestNotifsKey,
            val,
            (v) => _jobRequestNotifs = v,
          ),
        ),
      );
    }

    if (_matchesSearch('Job Updates')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildSwitchTile(
          key: const Key('provider_row_job_updates'),
          switchKey: const Key('provider_switch_job_updates'),
          title: 'Job Updates',
          value: _jobUpdatesNotifs,
          onChanged: (val) => _setNotification(
            SharedPreferencesHelper.providerJobUpdatesNotifsKey,
            val,
            (v) => _jobUpdatesNotifs = v,
          ),
        ),
      );
    }

    if (_matchesSearch('Payment Notifications')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildSwitchTile(
          key: const Key('provider_row_payment_notifications'),
          switchKey: const Key('provider_switch_payment_notifications'),
          title: 'Payment Notifications',
          value: _paymentNotifs,
          onChanged: (val) => _setNotification(
            SharedPreferencesHelper.providerPaymentNotifsKey,
            val,
            (v) => _paymentNotifs = v,
          ),
        ),
      );
    }

    if (_matchesSearch('Email Notifications')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildSwitchTile(
          key: const Key('provider_row_email_notifications'),
          switchKey: const Key('provider_switch_email_notifications'),
          title: 'Email Notifications',
          value: _emailNotifs,
          onChanged: (val) => _setNotification(
            SharedPreferencesHelper.providerEmailNotifsKey,
            val,
            (v) => _emailNotifs = v,
          ),
        ),
      );
    }

    if (_matchesSearch('Push Notifications')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildSwitchTile(
          key: const Key('provider_row_push_notifications'),
          switchKey: const Key('provider_switch_push_notifications'),
          title: 'Push Notifications',
          value: _pushNotifs,
          onChanged: (val) => _setNotification(
            SharedPreferencesHelper.providerPushNotifsKey,
            val,
            (v) => _pushNotifs = v,
          ),
        ),
      );
    }

    return Container(
      key: const Key('provider_card_notifications'),
      decoration: _cardDecoration(),
      child: Column(children: items),
    );
  }

  bool _hasMatchingNotificationItems() {
    return _matchesSearch('Job Request Notifications') ||
        _matchesSearch('Job Updates') ||
        _matchesSearch('Payment Notifications') ||
        _matchesSearch('Email Notifications') ||
        _matchesSearch('Push Notifications');
  }

  // ── 3. APP PREFERENCES CARD ──
  Widget _buildAppPreferencesCard() {
    final items = <Widget>[];

    if (_matchesSearch('Language')) {
      items.add(
        _buildValueTile(
          key: const Key('provider_item_pref_language'),
          valueKey: const Key('provider_pref_language_value'),
          title: 'Language',
          value: _selectedLanguage,
          onTap: () {
            _showSingleSelectDialog(
              title: 'Select Language',
              options: ['English (UK)', 'English (US)', 'Français', 'Deutsch', 'Español'],
              currentSelection: _selectedLanguage,
              onSelected: (val) => _selectedLanguage = val,
              prefKey: SharedPreferencesHelper.providerLanguageKey,
            );
          },
        ),
      );
    }

    if (_matchesSearch('Currency')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildValueTile(
          key: const Key('provider_item_pref_currency'),
          valueKey: const Key('provider_pref_currency_value'),
          title: 'Currency',
          value: _selectedCurrency,
          onTap: () {
            _showSingleSelectDialog(
              title: 'Select Currency',
              options: ['GBP (£)', 'EUR (€)', 'USD (\$)'],
              currentSelection: _selectedCurrency,
              onSelected: (val) => _selectedCurrency = val,
              prefKey: SharedPreferencesHelper.providerCurrencyKey,
            );
          },
        ),
      );
    }

    if (_matchesSearch('Time Zone')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildValueTile(
          key: const Key('provider_item_pref_timezone'),
          valueKey: const Key('provider_pref_timezone_value'),
          title: 'Time Zone',
          value: _selectedTimezone,
          onTap: () {
            _showSingleSelectDialog(
              title: 'Select Time Zone',
              options: ['Europe/London', 'Europe/Paris', 'America/New_York', 'UTC'],
              currentSelection: _selectedTimezone,
              onSelected: (val) => _selectedTimezone = val,
              prefKey: SharedPreferencesHelper.providerTimezoneKey,
            );
          },
        ),
      );
    }

    if (_matchesSearch('Date Format')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildValueTile(
          key: const Key('provider_item_pref_date_format'),
          valueKey: const Key('provider_pref_date_format_value'),
          title: 'Date Format',
          value: _selectedDateFormat,
          onTap: () {
            _showSingleSelectDialog(
              title: 'Select Date Format',
              options: ['DD/MM/YYYY', 'MM/DD/YYYY', 'YYYY-MM-DD'],
              currentSelection: _selectedDateFormat,
              onSelected: (val) => _selectedDateFormat = val,
              prefKey: SharedPreferencesHelper.providerDateFormatKey,
            );
          },
        ),
      );
    }

    return Container(
      key: const Key('provider_card_app_preferences'),
      decoration: _cardDecoration(),
      child: Column(children: items),
    );
  }

  bool _hasMatchingAppPrefItems() {
    return _matchesSearch('Language') ||
        _matchesSearch('Currency') ||
        _matchesSearch('Time Zone') ||
        _matchesSearch('Date Format');
  }

  // ── 4. COMPANY PREFERENCES CARD ──
  Widget _buildCompanyPreferencesCard() {
    final items = <Widget>[];

    if (_matchesSearch('Default Working Hours')) {
      items.add(
        _buildNavTile(
          key: const Key('provider_item_default_working_hours'),
          icon: Icons.access_time_rounded,
          title: 'Default Working Hours',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProviderServicesCoverageScreen(),
              ),
            );
          },
        ),
      );
    }

    if (_matchesSearch('Job Assignment Preferences')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildNavTile(
          key: const Key('provider_item_job_assignment_preferences'),
          icon: Icons.business_center_outlined,
          title: 'Job Assignment Preferences',
          onTap: () {
            _showInfoDialog('Job Assignment Preferences',
                'Job Assignment Mode: Manual RFQ Acceptance (Default).\nProviders receive client RFQs and can review proposals before committing.');
          },
        ),
      );
    }

    if (_matchesSearch('Service Availability')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildNavTile(
          key: const Key('provider_item_service_availability'),
          icon: Icons.calendar_today_outlined,
          title: 'Service Availability',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProviderServicesCoverageScreen(),
              ),
            );
          },
        ),
      );
    }

    return Container(
      key: const Key('provider_card_company_preferences'),
      decoration: _cardDecoration(),
      child: Column(children: items),
    );
  }

  bool _hasMatchingCompanyPrefItems() {
    return _matchesSearch('Default Working Hours') ||
        _matchesSearch('Job Assignment Preferences') ||
        _matchesSearch('Service Availability');
  }

  // ── 5. LEGAL & INFORMATION CARD ──
  Widget _buildLegalInfoCard() {
    final items = <Widget>[];

    if (_matchesSearch('Terms & Conditions')) {
      items.add(
        _buildSimpleNavTile(
          key: const Key('provider_item_terms_conditions'),
          title: 'Terms & Conditions',
          onTap: () {
            _showInfoDialog(
              'Terms & Conditions',
              'By providing services on MasonBees, providers agree to uphold verified quality standards, adhere to commercial terms, and respect user privacy.\n\nFull legal document available at: ${SupportConfig.termsConditionsUrl}',
            );
          },
        ),
      );
    }

    if (_matchesSearch('Privacy Policy')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        _buildSimpleNavTile(
          key: const Key('provider_item_privacy_policy'),
          title: 'Privacy Policy',
          onTap: () {
            _showInfoDialog(
              'Privacy Policy',
              'MasonBees protects all company and individual data with 256-bit encryption. We never sell your business or customer records.\n\nFull policy available at: ${SupportConfig.privacyPolicyUrl}',
            );
          },
        ),
      );
    }

    if (_matchesSearch('App Version')) {
      if (items.isNotEmpty) items.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)));
      items.add(
        Padding(
          key: const Key('provider_item_app_version'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'App Version',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Text(
                _appVersion,
                key: const Key('provider_app_version_value'),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      key: const Key('provider_card_legal_info'),
      decoration: _cardDecoration(),
      child: Column(children: items),
    );
  }

  bool _hasMatchingLegalItems() {
    return _matchesSearch('Terms & Conditions') ||
        _matchesSearch('Privacy Policy') ||
        _matchesSearch('App Version');
  }

  // ── 6. BOTTOM BUTTONS (Contact Support & Logout) ──
  Widget _buildBottomButtons() {
    return Column(
      children: [
        // Contact MasonBees Support Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const Key('provider_btn_contact_support'),
            onPressed: () {
              _showInfoDialog(
                'Contact MasonBees Support',
                'MasonBees Provider Support is available Monday - Friday, 9am - 6pm.\n\nEmail: ${SupportConfig.supportEmail}\nPhone: ${SupportConfig.supportPhone}',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              elevation: 0,
              side: const BorderSide(color: Color(0xFFE2E8F0)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.headset_mic_outlined,
                  color: Color(0xFF0F766E),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Contact MasonBees Support',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F766E),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Log Out Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const Key('provider_btn_logout'),
            onPressed: _handleLogout,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFF1F2),
              elevation: 0,
              side: const BorderSide(color: Color(0xFFFFE4E6)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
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
                  'Log Out',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFE11D48),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── REUSABLE ROW WIDGETS ──
  Widget _buildNavTile({
    required Key key,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFE6F7F5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Icon(icon, color: const Color(0xFF0F766E), size: 18),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF94A3B8),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleNavTile({
    required Key key,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF94A3B8),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required Key key,
    required Key switchKey,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
          Switch(
            key: switchKey,
            value: value,
            activeColor: const Color(0xFF0F766E),
            activeTrackColor: const Color(0xFF0F766E).withValues(alpha: 0.3),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFCBD5E1),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildValueTile({
    required Key key,
    required Key valueKey,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
            Row(
              children: [
                Text(
                  value,
                  key: valueKey,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF94A3B8),
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFF1F5F9)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.02),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
}
