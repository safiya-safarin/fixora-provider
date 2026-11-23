import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_colors.dart';
import '../../../provider/screens/home/provider_home_screen.dart';
import '../../../provider/screens/auth/provider_login_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../../utils/shared_preferences_helper.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    await Future.delayed(const Duration(seconds: 3));
    final token = await SharedPreferencesHelper.getToken();
    final isLoggedIn = await SharedPreferencesHelper.isLoggedIn();
    final isDemoSession = await SharedPreferencesHelper.isProviderDemoSession();
    final hasCompletedOnboarding = await SharedPreferencesHelper.getOnboardingCompleted();
    
    if (!mounted) return;

    if ((token != null && token.isNotEmpty) || isLoggedIn || isDemoSession) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const ProviderHomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    } else if (hasCompletedOnboarding) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const ProviderLoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const OnboardingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Text(
          'Fixora Provider',
          style: GoogleFonts.poppins(
            color: AppColors.accent,
            fontSize: 44,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.5,
          ),
        ).animate().fadeIn(duration: 800.ms).scale(
              duration: 800.ms,
              begin: const Offset(0.8, 0.8),
              curve: Curves.easeOutBack,
            ),
      ),
    );
  }
}
