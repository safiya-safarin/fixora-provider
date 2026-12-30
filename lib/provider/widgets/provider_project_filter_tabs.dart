import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/provider_project_model.dart';

/// Reusable filter tabs widget matching the 4 tabs: All, Active, Upcoming, Completed
class ProviderProjectFilterTabs extends StatelessWidget {
  final ProviderProjectTab selectedTab;
  final ValueChanged<ProviderProjectTab> onTabSelected;

  const ProviderProjectFilterTabs({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _inactiveGrey = Color(0xFF94A3B8);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _buildTabItem(
              ProviderProjectTab.all,
              'All',
              'provider_tab_all',
            ),
          ),
          Expanded(
            child: _buildTabItem(
              ProviderProjectTab.active,
              'Active',
              'provider_tab_active',
            ),
          ),
          Expanded(
            child: _buildTabItem(
              ProviderProjectTab.upcoming,
              'Upcoming',
              'provider_tab_upcoming',
            ),
          ),
          Expanded(
            child: _buildTabItem(
              ProviderProjectTab.completed,
              'Completed',
              'provider_tab_completed',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(ProviderProjectTab tab, String title, String keyString) {
    final isSelected = selectedTab == tab;

    return InkWell(
      key: Key(keyString),
      onTap: () => onTabSelected(tab),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? _tealColor : _inactiveGrey,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: 2.5,
              width: 32,
              decoration: BoxDecoration(
                color: isSelected ? _tealColor : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
