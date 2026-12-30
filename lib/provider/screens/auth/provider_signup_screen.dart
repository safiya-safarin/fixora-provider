import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../shared/providers/auth_provider.dart';
import '../../../shared/utils/responsive_helper.dart';
import '../../../shared/utils/shared_preferences_helper.dart';
import '../home/provider_home_screen.dart';
import 'provider_login_screen.dart';

class ProviderSignupScreen extends StatefulWidget {
  const ProviderSignupScreen({super.key});

  @override
  State<ProviderSignupScreen> createState() => _ProviderSignupScreenState();
}

class _ProviderSignupScreenState extends State<ProviderSignupScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  final GlobalKey _emailKey = GlobalKey();
  final GlobalKey _passwordKey = GlobalKey();
  final GlobalKey _confirmPasswordKey = GlobalKey();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;

  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _termsError;
  String? _authError;
  bool _isConflictError = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(() {
      if ((_emailError != null || _authError != null) &&
          _emailController.text.trim().isNotEmpty) {
        setState(() {
          _emailError = null;
          _authError = null;
          _isConflictError = false;
        });
      }
    });
    _passwordController.addListener(() {
      if ((_passwordError != null || _authError != null) &&
          _passwordController.text.trim().isNotEmpty) {
        setState(() {
          _passwordError = null;
          _authError = null;
          _isConflictError = false;
        });
      }
    });
    _confirmPasswordController.addListener(() {
      if ((_confirmPasswordError != null || _authError != null) &&
          _confirmPasswordController.text.trim().isNotEmpty) {
        setState(() {
          _confirmPasswordError = null;
          _authError = null;
          _isConflictError = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    String? emailErr;
    String? passwordErr;
    String? confirmErr;
    String? termsErr;

    if (email.isEmpty) {
      emailErr = 'Email is required';
    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      emailErr = 'Please enter a valid email address';
    }

    if (password.isEmpty) {
      passwordErr = 'Password is required';
    } else if (password.length < 8) {
      passwordErr = 'Password must be at least 8 characters';
    } else if (password.length > 128) {
      passwordErr = 'Password must be at most 128 characters';
    } else if (!RegExp(r'[A-Za-z]').hasMatch(password) ||
        !RegExp(r'\d').hasMatch(password)) {
      passwordErr =
          'Password must contain at least one letter and one number';
    }

    if (confirmPassword.isEmpty) {
      confirmErr = 'Please confirm your password';
    } else if (password != confirmPassword) {
      confirmErr = 'Passwords do not match';
    }

    if (!_agreeToTerms) {
      termsErr = 'Please agree to the Terms & Conditions and Privacy Policy';
    }

    setState(() {
      _emailError = emailErr;
      _passwordError = passwordErr;
      _confirmPasswordError = confirmErr;
      _termsError = termsErr;
    });

    if (emailErr != null || passwordErr != null || confirmErr != null) {
      final firstKey = emailErr != null
          ? _emailKey
          : (passwordErr != null ? _passwordKey : _confirmPasswordKey);
      if (firstKey.currentContext != null) {
        Scrollable.ensureVisible(
          firstKey.currentContext!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
      return false;
    }

    if (termsErr != null) {
      return false;
    }

    return true;
  }

  void _navigateToLogin({String? initialEmail, bool hideSnackBar = false}) {
    if (!mounted) return;
    if (hideSnackBar) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ProviderLoginScreen(initialEmail: initialEmail),
      ),
    );
  }

  Future<void> _handleSignup() async {
    if (_isLoading) return;
    if (!_validateForm()) return;

    setState(() {
      _isLoading = true;
      _authError = null;
      _isConflictError = false;
    });

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;
    final prefix = email.split('@').first.trim();
    final companyName = prefix.isNotEmpty ? prefix : 'MasonBees Provider';
    final authProvider = context.read<AuthProvider>();

    bool success = false;
    String? storedToken;
    try {
      success = await authProvider.signup(
        name: companyName,
        phone: '',
        email: email,
        password: password,
        confirmPassword: _confirmPasswordController.text,
        termsAccepted: _agreeToTerms,
        isProvider: true,
      );
      storedToken = await SharedPreferencesHelper.getToken();
    } catch (_) {
      success = false;
    }

    if (!mounted) return;

    if (success) {
      setState(() => _isLoading = false);

      if (storedToken != null && storedToken.isNotEmpty) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ProviderHomeScreen()),
          (route) => false,
        );
        return;
      }

      final successMsg =
          (authProvider.lastSignupResponse?.message.isNotEmpty ?? false)
              ? authProvider.lastSignupResponse!.message
              : 'Account created successfully. Please log in to continue.';
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            successMsg,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFF0F766E),
        ),
      );

      _navigateToLogin(initialEmail: email);
      return;
    }

    final rawError = authProvider.errorMessage?.trim() ?? '';
    final normalizedRaw = rawError.toLowerCase();
    final errorMessage = (normalizedRaw == 'server error' ||
            normalizedRaw == 'internal server error.')
        ? 'Unable to complete sign up right now. Please try again shortly.'
        : (rawError.isNotEmpty
            ? rawError
            : 'Signup failed. Please check your details and try again.');

    final isConflict =
        authProvider.errorStatusCode == 409 ||
        normalizedRaw.contains('already exists') ||
        normalizedRaw.contains('already registered');

    setState(() {
      _isLoading = false;
      _authError = errorMessage;
      _isConflictError = isConflict;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          errorMessage,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
        ),
        backgroundColor: const Color(0xFFE11D48),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        action: isConflict
            ? SnackBarAction(
                label: 'Log in',
                textColor: Colors.white,
                onPressed: () =>
                    _navigateToLogin(initialEmail: email, hideSnackBar: true),
              )
            : null,
      ),
    );
  }

  void _handleGoogleLogin() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Google Sign-In is not configured for provider mode yet.'),
      ),
    );
  }

  void _handleAppleLogin() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Apple Sign-In is not configured for this device/platform.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: ResponsiveHelper.responsiveHorizontalPadding(
            context,
            mobile: 20.0,
            tablet: 32.0,
          ),
          child: ResponsiveHelper.constrainedCentered(
            maxWidth: ResponsiveHelper.kMaxFormWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 12),
                // Top bar with Back Button
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    key: const Key('provider_signup_back_button'),
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Color(0xFF1E293B),
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Brand Emblem & App Name
                _buildBrandHeader(),
                const SizedBox(height: 18),

                // Heading & Subtitle
                Text(
                  'Start Your Journey',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Join us for match your unique style',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 24),

                // Main Form Card (matching right phone mockup with button inside card)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Social Login Buttons Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildSocialButton(
                              key: const Key('provider_signup_apple_button'),
                              icon: const FaIcon(
                                FontAwesomeIcons.apple,
                                size: 20,
                                color: Color(0xFF0F172A),
                              ),
                              label: 'Apple',
                              onTap: _handleAppleLogin,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSocialButton(
                              key: const Key('provider_signup_google_button'),
                              icon: SvgPicture.asset(
                                'assets/images/google_logo.svg',
                                width: 20,
                                height: 20,
                                placeholderBuilder: (context) => const FaIcon(
                                  FontAwesomeIcons.google,
                                  size: 18,
                                  color: Color(0xFFEA4335),
                                ),
                              ),
                              label: 'Google',
                              onTap: _handleGoogleLogin,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Divider
                      Row(
                        children: [
                          const Expanded(
                            child: Divider(color: Color(0xFFE2E8F0), thickness: 1),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'OR LOGIN WITH',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(color: Color(0xFFE2E8F0), thickness: 1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Email Field
                      Text(
                        'Email',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        key: _emailKey,
                        child: TextFormField(
                          key: const Key('provider_signup_email_input'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF0F172A),
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            hintText: 'brittnilonda5487@gmail.com',
                            hintStyle: GoogleFonts.poppins(
                              color: const Color(0xFFCBD5E1),
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(
                              Icons.mail_outline_rounded,
                              color: Color(0xFF94A3B8),
                              size: 20,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFF0F766E),
                                width: 1.5,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: Colors.red.shade400),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_emailError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _emailError!,
                          key: const Key('provider_signup_email_error'),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.red.shade600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Password Field
                      Text(
                        'Password',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        key: _passwordKey,
                        child: TextFormField(
                          key: const Key('provider_signup_password_input'),
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF0F172A),
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            hintText: 'password',
                            hintStyle: GoogleFonts.poppins(
                              color: const Color(0xFFCBD5E1),
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                              color: Color(0xFF94A3B8),
                              size: 20,
                            ),
                            suffixIcon: IconButton(
                              key: const Key('provider_signup_toggle_password_visibility'),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: const Color(0xFF94A3B8),
                                size: 20,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFF0F766E),
                                width: 1.5,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: Colors.red.shade400),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_passwordError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _passwordError!,
                          key: const Key('provider_signup_password_error'),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.red.shade600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Confirm Password Field (matching mockup "Conform Password")
                      Text(
                        'Confirm Password',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        key: _confirmPasswordKey,
                        child: TextFormField(
                          key: const Key('provider_signup_confirm_password_input'),
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _handleSignup(),
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF0F172A),
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            hintText: 'Confirm password',
                            hintStyle: GoogleFonts.poppins(
                              color: const Color(0xFFCBD5E1),
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                              color: Color(0xFF94A3B8),
                              size: 20,
                            ),
                            suffixIcon: IconButton(
                              key: const Key('provider_signup_toggle_confirm_password_visibility'),
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: const Color(0xFF94A3B8),
                                size: 20,
                              ),
                              onPressed: () => setState(
                                () => _obscureConfirmPassword = !_obscureConfirmPassword,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFF0F766E),
                                width: 1.5,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: Colors.red.shade400),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_confirmPasswordError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _confirmPasswordError!,
                          key: const Key('provider_signup_confirm_password_error'),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.red.shade600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),

                      // Terms & Conditions Checkbox Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              key: const Key('provider_signup_terms_checkbox'),
                              value: _agreeToTerms,
                              activeColor: const Color(0xFF0F766E),
                              checkColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              side: const BorderSide(
                                color: Color(0xFFCBD5E1),
                                width: 1.5,
                              ),
                              onChanged: (val) {
                                setState(() {
                                  _agreeToTerms = val ?? false;
                                  if (_agreeToTerms) _termsError = null;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _agreeToTerms = !_agreeToTerms;
                                  if (_agreeToTerms) _termsError = null;
                                });
                              },
                              child: RichText(
                                text: TextSpan(
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: const Color(0xFF64748B),
                                  ),
                                  children: const [
                                    TextSpan(text: 'I agree to the '),
                                    TextSpan(
                                      text: 'Term & Condition',
                                      style: TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(text: ' and '),
                                    TextSpan(
                                      text: 'Privacy',
                                      style: TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_termsError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _termsError!,
                          key: const Key('provider_signup_terms_error'),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.red.shade600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      if (_authError != null) ...[
                        Container(
                          key: const Key('provider_signup_auth_error'),
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _authError!,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: const Color(0xFFB91C1C),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (_isConflictError) ...[
                                const SizedBox(height: 6),
                                GestureDetector(
                                  key: const Key(
                                    'provider_signup_conflict_login_button',
                                  ),
                                  onTap: () => _navigateToLogin(
                                    initialEmail:
                                        _emailController.text.trim().toLowerCase(),
                                    hideSnackBar: true,
                                  ),
                                  child: Text(
                                    'Sign in to existing account →',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: const Color(0xFF0F766E),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],

                      // Primary Button inside card (matches right phone mockup: "Sign in" / "Create Account")
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          key: const Key('provider_signup_submit_button'),
                          onPressed: _isLoading ? null : _handleSignup,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F766E),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            shadowColor: const Color(0xFF0F766E).withValues(alpha: 0.3),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Sign in',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Bottom Login Switcher (matching mockup: "Don't have an account? Log in" / "Already have an account? Log in")
                GestureDetector(
                  key: const Key('provider_goto_login_button'),
                  onTap: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    if (_authError != null || _isConflictError) {
                      setState(() {
                        _authError = null;
                        _isConflictError = false;
                      });
                    }
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const ProviderLoginScreen(),
                        ),
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: const Color(0xFF64748B),
                        ),
                        children: const [
                          TextSpan(text: 'Already have an account? '),
                          TextSpan(
                            text: 'Log in',
                            style: TextStyle(
                              color: Color(0xFF0F766E),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F766E).withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/icon/app_icon.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: const Color(0xFF0F766E),
              child: const Icon(
                Icons.handyman_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'masonbees',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton({
    required Key key,
    required Widget icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
