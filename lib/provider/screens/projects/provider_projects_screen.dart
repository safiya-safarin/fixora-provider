import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../home/provider_home_screen.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import '../../models/provider_project_model.dart';
import 'provider_project_details_screen.dart';
import '../../repositories/provider_project_repository.dart';
import '../../widgets/provider_project_card.dart';
import '../../widgets/provider_project_filter_tabs.dart';
import '../../widgets/provider_project_summary_card.dart';

class ProviderProjectsScreen extends StatefulWidget {
  final ProviderProjectTab initialTab;
  final IProviderProjectRepository? repository;
  final List<ProviderProjectModel>? initialProjects;

  const ProviderProjectsScreen({
    super.key,
    this.initialTab = ProviderProjectTab.all,
    this.repository,
    this.initialProjects,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _backgroundColor = Color(0xFFF8FAFC);
  static const Color _textGrey = Color(0xFF64748B);

  @override
  State<ProviderProjectsScreen> createState() => _ProviderProjectsScreenState();
}

class _ProviderProjectsScreenState extends State<ProviderProjectsScreen> {
  late final IProviderProjectRepository _repository;
  late ProviderProjectTab _selectedTab;

  List<ProviderProjectModel> _allProjects = [];
  bool _isLoading = false;
  String? _errorMessage;
  final Set<String> _startingJobIds = {};

  int _inProgressCount = 0;
  int _upcomingCount = 0;
  int _finishedCount = 0;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderProjectRepository();
    _selectedTab = widget.initialTab;

    if (widget.initialProjects != null) {
      _allProjects = List.from(widget.initialProjects!);
      _updateCountsFromList(_allProjects);
    } else {
      _loadProjects();
    }
  }

  void _updateCountsFromList(List<ProviderProjectModel> list) {
    setState(() {
      _inProgressCount = list
          .where((p) =>
              p.status == ProviderProjectStatus.inProgress ||
              p.status == ProviderProjectStatus.onHold)
          .length;
      _upcomingCount =
          list.where((p) => p.status == ProviderProjectStatus.upcoming).length;
      _finishedCount =
          list.where((p) => p.status == ProviderProjectStatus.completed).length;
    });
  }

  Future<void> _loadProjects() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _repository.getProjects(tab: ProviderProjectTab.all);
      if (mounted) {
        setState(() {
          _allProjects = list;
          _isLoading = false;
        });
        _updateCountsFromList(list);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  List<ProviderProjectModel> get _filteredProjects {
    switch (_selectedTab) {
      case ProviderProjectTab.all:
        return _allProjects;
      case ProviderProjectTab.active:
        return _allProjects
            .where((p) =>
                p.status == ProviderProjectStatus.inProgress ||
                p.status == ProviderProjectStatus.onHold)
            .toList();
      case ProviderProjectTab.upcoming:
        return _allProjects
            .where((p) => p.status == ProviderProjectStatus.upcoming)
            .toList();
      case ProviderProjectTab.completed:
        return _allProjects
            .where((p) => p.status == ProviderProjectStatus.completed)
            .toList();
    }
  }

  Future<void> _onStartJob(ProviderProjectModel project) async {
    if (_startingJobIds.contains(project.id)) return;

    setState(() => _startingJobIds.add(project.id));

    try {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderProjectDetailsScreen(
            projectId: project.id,
            preloadedModel: project,
            repository: _repository,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _startingJobIds.remove(project.id));
        _loadProjects();
      }
    }
  }

  void _navigateToProjectDetails(ProviderProjectModel project) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderProjectDetailsScreen(
          projectId: project.id,
          preloadedModel: project,
          repository: _repository,
        ),
      ),
    ).then((_) {
      _loadProjects();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProviderProjectsScreen._backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Section with Header & Floating Summary Cards
            _buildHeaderWithSummaryCards(),

            // Filter Tabs
            const SizedBox(height: 12),
            ProviderProjectFilterTabs(
              selectedTab: _selectedTab,
              onTabSelected: (tab) => setState(() => _selectedTab = tab),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // Project Cards List / Empty / Loading / Error
            Expanded(
              child: RefreshIndicator(
                color: ProviderProjectsScreen._tealColor,
                onRefresh: _loadProjects,
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const ProviderBottomNavWidget(
        currentIndex: 0,
      ),
    );
  }

  Widget _buildHeaderWithSummaryCards() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: ProviderProjectsScreen._tealColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Action: Back Button
          Padding(
            padding: const EdgeInsets.only(top: 14, left: 20, right: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                key: const Key('provider_btn_back_projects'),
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => ProviderHomeScreen()),
                      (route) => false,
                    );
                  }
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Title: My Projects
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Projects',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Manage all your service projects.',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3 Summary Cards Row
          Padding(
            padding: const EdgeInsets.only(left: 18, right: 18, bottom: 18),
            child: Row(
              children: [
                // 1. IN PROGRESS
                ProviderProjectSummaryCard(
                  cardKey: const Key('provider_summary_card_in_progress'),
                  icon: Icons.business_center_rounded,
                  iconBgColor: const Color(0xFFE6F7F5),
                  iconColor: ProviderProjectsScreen._tealColor,
                  count: _inProgressCount,
                  label: 'IN PROGRESS',
                  dotColor: ProviderProjectsScreen._tealColor,
                  onTap: () =>
                      setState(() => _selectedTab = ProviderProjectTab.active),
                ),
                const SizedBox(width: 10),

                // 2. UPCOMING
                ProviderProjectSummaryCard(
                  cardKey: const Key('provider_summary_card_upcoming'),
                  icon: Icons.calendar_today_outlined,
                  iconBgColor: const Color(0xFFE0F2FE),
                  iconColor: const Color(0xFF0284C7),
                  count: _upcomingCount,
                  label: 'UPCOMING',
                  dotColor: const Color(0xFF0284C7),
                  onTap: () =>
                      setState(() => _selectedTab = ProviderProjectTab.upcoming),
                ),
                const SizedBox(width: 10),

                // 3. FINISHED
                ProviderProjectSummaryCard(
                  cardKey: const Key('provider_summary_card_finished'),
                  icon: Icons.check_circle_outline_rounded,
                  iconBgColor: const Color(0xFFDCFCE7),
                  iconColor: const Color(0xFF16A34A),
                  count: _finishedCount,
                  label: 'FINISHED',
                  dotColor: const Color(0xFF16A34A),
                  onTap: () =>
                      setState(() => _selectedTab = ProviderProjectTab.completed),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _allProjects.isEmpty) {
      return const Center(
        key: Key('provider_projects_loading'),
        child: CircularProgressIndicator(
          color: ProviderProjectsScreen._tealColor,
        ),
      );
    }

    if (_errorMessage != null && _allProjects.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 40, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: ProviderProjectsScreen._textGrey,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                key: const Key('provider_btn_retry_projects'),
                onPressed: _loadProjects,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ProviderProjectsScreen._tealColor,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final projects = _filteredProjects;

    if (projects.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        return ProviderProjectCard(
          project: project,
          onTap: () => _navigateToProjectDetails(project),
          onStartJob: _onStartJob,
          isStartingJob: _startingJobIds.contains(project.id),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    String emptyTitle = 'No projects found';
    String emptySubtitle = 'Projects assigned to your team will appear here.';

    switch (_selectedTab) {
      case ProviderProjectTab.active:
        emptyTitle = 'No active projects in progress';
        emptySubtitle = 'Projects currently underway will appear here.';
        break;
      case ProviderProjectTab.upcoming:
        emptyTitle = 'No upcoming projects scheduled';
        emptySubtitle = 'Scheduled or upcoming jobs will appear here.';
        break;
      case ProviderProjectTab.completed:
        emptyTitle = 'No completed projects';
        emptySubtitle = 'Finished jobs and invoices will be listed here.';
        break;
      case ProviderProjectTab.all:
        break;
    }

    return Center(
      key: Key('provider_projects_empty_${_selectedTab.name}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.work_off_outlined,
              size: 46,
              color: Color(0xFFCBD5E1),
            ),
            const SizedBox(height: 12),
            Text(
              emptyTitle,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ProviderProjectsScreen._darkNavy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              emptySubtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: ProviderProjectsScreen._textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
