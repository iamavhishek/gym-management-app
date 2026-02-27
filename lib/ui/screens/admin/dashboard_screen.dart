import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_management_app/core/blocs/gym/gym_bloc.dart';
import 'package:gym_management_app/core/blocs/gym/gym_state.dart';
import 'package:gym_management_app/core/blocs/stats/stats_bloc.dart';
import 'package:gym_management_app/core/blocs/stats/stats_event.dart';
import 'package:gym_management_app/core/blocs/stats/stats_state.dart';
import 'package:gym_management_app/ui/config/theme.dart';
import 'package:gym_management_app/ui/widgets/admin_top_bar.dart';
import 'package:gym_management_app/ui/widgets/dashboard/daily_checkins_chart.dart';
import 'package:gym_management_app/ui/widgets/dashboard/live_activity_widget.dart';
import 'package:gym_management_app/ui/widgets/dashboard/recent_members_table.dart';
import 'package:gym_management_app/ui/widgets/gym_stat_card.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String _selectedChartPeriod = 'Weekly';

  @override
  void initState() {
    super.initState();
    // Logic moved to BlocListener for GymBloc
  }

  void _loadDashboard() {
    context.read<StatsBloc>().add(const StatsEvent.fetchDashboard());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GymBloc, GymState>(
      listener: (context, state) {
        state.maybeWhen(
          loaded: (availableGyms, selectedGym) {
            if (selectedGym != null) {
              _loadDashboard();
            }
          },
          orElse: () {},
        );
      },
      builder: (context, gymState) {
        return gymState.maybeWhen(
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          needsSelection: (availableGyms) => const Scaffold(
            backgroundColor: Color(0xFFF8FAFC),
            body: Padding(
              padding: EdgeInsets.all(40),
              child: Column(
                children: [
                  AdminTopBar(),
                  Spacer(),
                  Center(
                    child: Text(
                      'Please select a gym from the top bar to view data.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Spacer(),
                ],
              ),
            ),
          ),
          loaded: (availableGyms, selectedGym) {
            if (selectedGym == null) {
              return const Scaffold(
                body: Center(child: Text('No gym selected.')),
              );
            }
            return Scaffold(
              backgroundColor: const Color(0xFFF8FAFC),
              body: BlocBuilder<StatsBloc, StatsState>(
                builder: (context, statsState) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.of(context).size.width > 900
                          ? 40
                          : 20,
                      vertical: 32,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AdminTopBar(),
                        const SizedBox(height: 32),
                        _buildBreadcrumbs(),
                        const SizedBox(height: 24),
                        statsState.maybeWhen(
                          loading: () => const Center(
                            child: Padding(
                              padding: EdgeInsets.all(40),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          dashboardLoaded: (stats) => _buildStatsGrid(stats),
                          error: (message) =>
                              Center(child: Text('Error: $message')),
                          orElse: () => _buildStatsGrid({}), // Fallback
                        ),
                        const SizedBox(height: 32),
                        _buildMainContentSection(),
                        const SizedBox(height: 32),
                        _buildRecentMembersSection(),
                      ],
                    ),
                  );
                },
              ),
            );
          },
          orElse: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        );
      },
    );
  }

  Widget _buildBreadcrumbs() {
    return Row(
      children: [
        Text(
          'Home',
          style: GoogleFonts.inter(
            color: AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.chevron_right_rounded,
            size: 16,
            color: AppTheme.textSecondary,
          ),
        ),
        Text(
          'Analytics Dashboard',
          style: GoogleFonts.inter(
            color: AppTheme.primaryDark,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> stats) {
    final width = MediaQuery.of(context).size.width;
    int crossAxisCount = 4;
    if (width < 500) {
      crossAxisCount = 2;
    } else if (width < 1100) {
      crossAxisCount = 2;
    }

    return GridView.count(
      crossAxisCount: crossAxisCount,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: width < 500 ? 1.4 : (width < 1100 ? 2.2 : 2.5),
      children: [
        GymStatCard(
          label: 'Total Members',
          value: '${stats['totalMembers'] ?? '0'}',
          icon: Icons.people_outline_rounded,
          growth: '12%',
          isPositive: true,
          color: AppTheme.primaryBlue,
        ),
        GymStatCard(
          label: 'Active Subs',
          value: '${stats['activeSubs'] ?? '0'}',
          icon: Icons.verified_user_outlined,
          growth: '5%',
          isPositive: true,
          color: const Color(0xFF10B981),
        ),
        GymStatCard(
          label: 'Monthly Revenue',
          value: '${stats['monthlyRevenue'] ?? '0'}',
          icon: Icons.account_balance_wallet_outlined,
          growth: '8.4%',
          isPositive: true,
          color: AppTheme.primaryBlue,
        ),
        GymStatCard(
          label: 'Attendance Rate',
          value: '${stats['attendanceRate'] ?? '0'}%',
          icon: Icons.analytics_outlined,
          growth: '2.1%',
          isPositive: false,
          color: Colors.orange,
        ),
      ],
    );
  }

  Widget _buildMainContentSection() {
    final width = MediaQuery.of(context).size.width;
    if (width > 1100) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 7, child: _buildChartCard()),
          const SizedBox(width: 24),
          Expanded(flex: 3, child: _buildLiveActivityCard()),
        ],
      );
    }
    return Column(
      children: [
        _buildChartCard(),
        const SizedBox(height: 24),
        _buildLiveActivityCard(),
      ],
    );
  }

  Widget _buildChartCard() {
    String title = 'Check-ins';
    String count = '0';
    String subtitle = '';

    switch (_selectedChartPeriod) {
      case 'Daily':
        title = 'Daily Check-ins';
        count = '142';
        subtitle = 'Total visits in the last 24 hours';
        break;
      case 'Weekly':
        title = 'Weekly Check-ins';
        count = '856';
        subtitle = 'Total visits this week';
        break;
      case 'Monthly':
        title = 'Monthly Check-ins';
        count = '3,420';
        subtitle = 'Total visits this month';
        break;
    }

    return Container(
      height: 480,
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.premiumDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            count,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _buildChartToggle(),
            ],
          ),
          const SizedBox(height: 32),
          Expanded(child: DailyCheckInsChart(period: _selectedChartPeriod)),
        ],
      ),
    );
  }

  Widget _buildChartToggle() {
    if (MediaQuery.of(context).size.width < 500) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _toggleBtn('Daily'),
          _toggleBtn('Weekly'),
          _toggleBtn('Monthly'),
        ],
      ),
    );
  }

  Widget _toggleBtn(String label) {
    final bool active = _selectedChartPeriod == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedChartPeriod = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: active ? AppTheme.primaryBlue : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildLiveActivityCard() {
    return Container(
      height: 480,
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.premiumDecoration(),
      child: const SingleChildScrollView(child: LiveActivityWidget()),
    );
  }

  Widget _buildRecentMembersSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.premiumDecoration(),
      child: const RecentMembersTable(),
    );
  }
}
