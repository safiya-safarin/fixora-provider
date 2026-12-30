import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../shared/api/api_exception.dart';
import '../../../shared/utils/shared_preferences_helper.dart';
import '../home/provider_home_screen.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import '../../models/provider_project_model.dart';
import 'provider_project_details_screen.dart';
import '../../repositories/provider_project_repository.dart';
import '../../widgets/provider_project_card.dart';
import '../../widgets/provider_project_filter_tabs.dart';
import '../../widgets/provider_project_summary_card.dart';
import '../../widgets/amazon_promo_banner.dart';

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
  static const Color _backgroundColor = Color(0xFFFAF6F0);
  static const Color _textGrey = Color(0xFF64748B);

  @override
  State<ProviderProjectsScreen> createState() => _ProviderProjectsScreenState();
}

class _ProviderProjectsScreenState extends State<ProviderProjectsScreen> {
  late final IProviderProjectRepository _repository;
  late ProviderProjectTab _selectedTab;

  List<ProviderProjectModel> _allProjects = [];
  bool _isLoading = false;
  bool _isPendingApproval = false;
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
          .where(
            (p) =>
                p.status == ProviderProjectStatus.inProgress ||
                p.status == ProviderProjectStatus.onHold,
          )
          .length;
      _upcomingCount = list
          .where((p) => p.status == ProviderProjectStatus.upcoming)
          .length;
      _finishedCount = list
          .where((p) => p.status == ProviderProjectStatus.completed)
          .length;
    });
  }

  Future<void> _onTabSelected(ProviderProjectTab tab) async {
    setState(() => _selectedTab = tab);
    if (widget.initialProjects != null) return;
    if (widget.repository == null) {
      final token = await SharedPreferencesHelper.getToken();
      if (token == null || token.trim().isEmpty) return;
    }

    try {
      final list = await _repository.getProjects(tab: tab);
      if (!mounted) return;
      if (tab == ProviderProjectTab.all) {
        setState(() {
          _allProjects = list;
          _isPendingApproval = false;
        });
        _updateCountsFromList(list);
      } else if (list.isNotEmpty) {
        setState(() {
          for (final item in list) {
            final idx = _allProjects.indexWhere((p) => p.id == item.id);
            if (idx != -1) {
              _allProjects[idx] = item;
            } else {
              _allProjects.add(item);
            }
          }
        });
      }
    } on ApiException catch (e) {
      if (e.statusCode == 403 && mounted) {
        setState(() {
          _isPendingApproval = true;
          _errorMessage =
              'Account pending approval. Projects will unlock once approved.';
        });
      }
    } catch (e) {
      debugPrint('Tab filter fetch fallback: $e');
    }
  }

  Future<void> _loadProjects() async {
    if (widget.repository == null) {
      final token = await SharedPreferencesHelper.getToken();
      if (token == null || token.trim().isEmpty) {
        if (mounted) {
          setState(() {
            _allProjects = [];
            _isLoading = false;
            _errorMessage = null;
          });
        }
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _isPendingApproval = false;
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
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          if (e.statusCode == 403) {
            _isPendingApproval = true;
            _errorMessage =
                'Account pending approval. Projects will unlock once approved.';
          } else {
            _errorMessage = e.message;
          }
          _isLoading = false;
        });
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
            .where(
              (p) =>
                  p.status == ProviderProjectStatus.inProgress ||
                  p.status == ProviderProjectStatus.onHold,
            )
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
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => ProviderProjectDetailsScreen(
              projectId: project.id,
              preloadedModel: project,
              repository: _repository,
            ),
          ),
        )
        .then((_) {
          _loadProjects();
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProviderProjectsScreen._backgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          color: ProviderProjectsScreen._tealColor,
          onRefresh: _loadProjects,
          child: CustomScrollView(
            key: const Key('provider_projects_scroll_view'),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(child: _buildHeaderWithSummaryCards()),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverToBoxAdapter(
                child: ProviderProjectFilterTabs(
                  selectedTab: _selectedTab,
                  onTabSelected: _onTabSelected,
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: AmazonPromoBanner(),
                ),
              ),
              const SliverToBoxAdapter(
                child: Divider(height: 1, color: Color(0xFFE2E8F0)),
              ),
              ..._buildProjectSlivers(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const ProviderBottomNavWidget(currentIndex: 2),
    );
  }

  Widget _buildHeaderWithSummaryCards() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: SizedBox(
              height: 42,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      key: const Key('provider_btn_back_projects'),
                      onTap: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => ProviderHomeScreen(),
                            ),
                            (route) => false,
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFAF6F0),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 15,
                          color: ProviderProjectsScreen._darkNavy,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F7F1),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: ProviderProjectsScreen._tealColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'MASONBEES PRO',
                          style: GoogleFonts.poppins(
                            color: ProviderProjectsScreen._tealColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Semantics(
                      label: 'Notifications',
                      child: Container(
                        key: const Key('provider_btn_notifications_projects'),
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFAF6F0),
                          shape: BoxShape.circle,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              size: 20,
                              color: ProviderProjectsScreen._darkNavy,
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF22C55E),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Projects',
                  style: GoogleFonts.poppins(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: ProviderProjectsScreen._darkNavy,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Manage and track all service projects',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                    color: ProviderProjectsScreen._textGrey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Row(
              children: [
                ProviderProjectSummaryCard(
                  cardKey: const Key('provider_summary_card_in_progress'),
                  count: _inProgressCount,
                  label: 'In Progress',
                  dotColor: ProviderProjectsScreen._tealColor,
                  badgeText: 'Live',
                  onTap: () =>
                      setState(() => _selectedTab = ProviderProjectTab.active),
                ),
                const SizedBox(width: 8),

                ProviderProjectSummaryCard(
                  cardKey: const Key('provider_summary_card_upcoming'),
                  count: _upcomingCount,
                  label: 'Pending',
                  dotColor: const Color(0xFFF59E0B),
                  onTap: () => setState(
                    () => _selectedTab = ProviderProjectTab.upcoming,
                  ),
                ),
                const SizedBox(width: 8),

                ProviderProjectSummaryCard(
                  cardKey: const Key('provider_summary_card_finished'),
                  count: _finishedCount,
                  label: 'Finished',
                  dotColor: const Color(0xFF8B5CF6),
                  onTap: () => setState(
                    () => _selectedTab = ProviderProjectTab.completed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildProjectSlivers() {
    if (_isLoading && _allProjects.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            key: Key('provider_projects_loading'),
            child: CircularProgressIndicator(
              color: ProviderProjectsScreen._tealColor,
            ),
          ),
        ),
      ];
    }

    if (_errorMessage != null && _allProjects.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isPendingApproval
                        ? Icons.hourglass_top_rounded
                        : Icons.error_outline_rounded,
                    size: 40,
                    color: _isPendingApproval
                        ? ProviderProjectsScreen._tealColor
                        : Colors.red,
                  ),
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
          ),
        ),
      ];
    }

    final projects = _filteredProjects;

    if (projects.isEmpty) {
      return [
        SliverFillRemaining(hasScrollBody: false, child: _buildEmptyState()),
      ];
    }

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          24 + MediaQuery.of(context).padding.bottom,
        ),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final project = projects[index];
            return ProviderProjectCard(
              project: project,
              onTap: () => _navigateToProjectDetails(project),
              onStartJob: _onStartJob,
              isStartingJob: _startingJobIds.contains(project.id),
            );
          }, childCount: projects.length),
        ),
      ),
    ];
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
