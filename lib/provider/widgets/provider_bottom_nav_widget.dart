import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../screens/earnings/provider_earnings_screen.dart';
import '../screens/home/provider_home_screen.dart';
import '../screens/profile/provider_profile_screen.dart';
import '../screens/schedule/provider_schedule_screen.dart';

/// Account-specific bottom navigation bar for Service Provider screens.
/// Features 4 tabs: Home, Earnings, Schedule, Profile.
class ProviderBottomNavWidget extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final bool useJobsAndMessages;

  const ProviderBottomNavWidget({
    super.key,
    required this.currentIndex,
    this.onTap,
    this.useJobsAndMessages = false,
  });

  void _onItemTapped(BuildContext context, int index) {
    if (onTap != null) {
      onTap!(index);
      return;
    }

    if (index == currentIndex) return;

    if (useJobsAndMessages) {
      switch (index) {
        case 0:
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const ProviderHomeScreen()),
            (route) => false,
          );
          break;
        case 1:
          _showPendingFeature(context, 'Jobs');
          break;
        case 2:
          _showPendingFeature(context, 'Messages');
          break;
        case 3:
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ProviderProfileScreen()),
          );
          break;
      }
      return;
    }

    switch (index) {
      case 0:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ProviderHomeScreen()),
          (route) => false,
        );
        break;
      case 1:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProviderEarningsScreen()),
        );
        break;
      case 2:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProviderScheduleScreen()),
        );
        break;
      case 3:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProviderProfileScreen()),
        );
        break;
    }
  }

  void _showPendingFeature(BuildContext context, String featureName) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$featureName screen is coming soon.',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: const Color(0xFF0F766E),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(
            color: Color(0xFFF1F5F9),
            width: 1.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              if (useJobsAndMessages) ...[
                _buildNavItem(
                  context: context,
                  key: const Key('provider_bottom_nav_home'),
                  index: 0,
                  icon: currentIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
                  label: 'Home',
                ),
                _buildNavItem(
                  context: context,
                  key: const Key('provider_bottom_nav_jobs'),
                  index: 1,
                  icon: currentIndex == 1
                      ? Icons.business_center_rounded
                      : Icons.business_center_outlined,
                  label: 'Jobs',
                ),
                _buildNavItem(
                  context: context,
                  key: const Key('provider_bottom_nav_messages'),
                  index: 2,
                  icon: currentIndex == 2
                      ? Icons.chat_bubble_rounded
                      : Icons.chat_bubble_outline_rounded,
                  label: 'Messages',
                ),
                _buildNavItem(
                  context: context,
                  key: const Key('provider_bottom_nav_profile'),
                  index: 3,
                  icon: currentIndex == 3 ? Icons.person_rounded : Icons.person_outline_rounded,
                  label: 'Profile',
                ),
              ] else ...[
                _buildNavItem(
                  context: context,
                  key: const Key('provider_bottom_nav_home'),
                  index: 0,
                  icon: currentIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
                  label: 'Home',
                ),
                _buildNavItem(
                  context: context,
                  key: const Key('provider_bottom_nav_earnings'),
                  index: 1,
                  icon: currentIndex == 1
                      ? Icons.account_balance_wallet_rounded
                      : Icons.account_balance_wallet_outlined,
                  label: 'Earnings',
                ),
                _buildNavItem(
                  context: context,
                  key: const Key('provider_bottom_nav_schedule'),
                  index: 2,
                  icon: currentIndex == 2
                      ? Icons.calendar_month_rounded
                      : Icons.calendar_month_outlined,
                  label: 'Schedule',
                ),
                _buildNavItem(
                  context: context,
                  key: const Key('provider_bottom_nav_profile'),
                  index: 3,
                  icon: currentIndex == 3 ? Icons.person_rounded : Icons.person_outline_rounded,
                  label: 'Profile',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required Key key,
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = currentIndex == index;
    final color = isSelected ? const Color(0xFF0F766E) : const Color(0xFF94A3B8);

    return Expanded(
      child: InkWell(
        key: key,
        onTap: () => _onItemTapped(context, index),
        splashColor: const Color(0xFF0F766E).withValues(alpha: 0.1),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

