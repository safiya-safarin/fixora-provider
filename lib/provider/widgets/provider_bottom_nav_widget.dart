import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/provider_project_model.dart';
import '../screens/earnings/provider_earnings_screen.dart';
import '../screens/home/provider_home_screen.dart';
import '../screens/jobs/provider_jobs_screen.dart';
import '../screens/profile/provider_profile_screen.dart';
import '../screens/projects/provider_projects_screen.dart';

/// Account-specific bottom navigation bar for Service Provider screens.
/// Home, Jobs, Projects, earnings, and Profile.
class ProviderBottomNavWidget extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const ProviderBottomNavWidget({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  void _onItemTapped(BuildContext context, int index) {
    if (onTap != null) {
      onTap!(index);
      return;
    }

    if (index == currentIndex) return;

    switch (index) {
      case 0:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ProviderHomeScreen()),
          (route) => false,
        );
        break;
      case 1:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProviderJobsScreen()),
        );
        break;
      case 2:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const ProviderProjectsScreen(
              initialTab: ProviderProjectTab.all,
            ),
          ),
        );
        break;
      case 3:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProviderEarningsScreen()),
        );
        break;
      case 4:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProviderProfileScreen()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Floating pill bottom navigation bar matching design
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).padding.bottom > 0
            ? MediaQuery.of(context).padding.bottom
            : 16,
        top: 6,
      ),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              context: context,
              key: const Key('provider_bottom_nav_home'),
              index: 0,
              icon: Icons.home_rounded,
              label: 'Home',
            ),
            _buildNavItem(
              context: context,
              key: const Key('provider_bottom_nav_jobs'),
              index: 1,
              icon: Icons.description_rounded,
              label: 'Jobs',
            ),
            _buildNavItem(
              context: context,
              key: const Key('provider_bottom_nav_projects'),
              index: 2,
              icon: Icons.work_rounded,
              label: 'Projects',
            ),
            _buildNavItem(
              context: context,
              key: const Key('provider_bottom_nav_earnings'),
              index: 3,
              icon: Icons.account_balance_wallet_rounded,
              label: 'earnings',
            ),
            _buildNavItem(
              context: context,
              key: const Key('provider_bottom_nav_profile'),
              index: 4,
              icon: currentIndex == 4
                  ? Icons.person_rounded
                  : Icons.person_outline_rounded,
              label: 'Profile',
            ),
          ],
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
    final color = isSelected ? const Color(0xFF0F766E) : const Color(0xFF64748B);

    return Expanded(
      child: InkWell(
        key: key,
        onTap: () => _onItemTapped(context, index),
        splashColor: const Color(0xFF0F766E).withValues(alpha: 0.1),
        highlightColor: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF0F766E).withValues(alpha: 0.08)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color,
                size: 22,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
