import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_management_app/core/blocs/gym/gym_bloc.dart';
import 'package:gym_management_app/core/blocs/gym/gym_state.dart';
import 'package:gym_management_app/core/blocs/member/member_bloc.dart';
import 'package:gym_management_app/core/blocs/member/member_event.dart';
import 'package:gym_management_app/core/blocs/member/member_state.dart';
import 'package:gym_management_app/core/config/routes.dart';
import 'package:gym_management_app/core/models/member_model.dart';
import 'package:gym_management_app/ui/config/theme.dart';
import 'package:gym_management_app/ui/widgets/admin_top_bar.dart';
import 'package:gym_management_app/ui/widgets/gym_stat_card.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  // Filters State
  String _searchQuery = '';
  String _filterPlan = 'All';
  String _filterStatus = 'All';
  String _filterGender = 'All';
  String _filterPayment = 'All';
  bool? _filterCheckedIn;
  DateTimeRange? _joinedDateRange;
  DateTimeRange? _expiryDateRange;

  @override
  Widget build(BuildContext context) {
    final hPadding = MediaQuery.of(context).size.width > 900 ? 40.0 : 20.0;

    return BlocConsumer<GymBloc, GymState>(
      listener: (context, state) {
        state.whenOrNull(
          loaded: (availableGyms, selectedGym) {
            if (selectedGym != null) {
              context.read<MemberBloc>().add(const FetchMembers());
            }
          },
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
                      'Please select a gym from the top bar to view members.',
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
              body: BlocBuilder<MemberBloc, MemberState>(
                builder: (context, memberState) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AdminTopBar(
                                showSearch: false,
                                title: 'Members Management',
                              ),
                              const SizedBox(height: 32),
                              _buildBreadcrumbs(),
                              const SizedBox(height: 24),
                              _buildHeader(),
                              const SizedBox(height: 32),
                              if (memberState is MemberLoaded)
                                _buildMemberStats(memberState.members)
                              else
                                _buildMemberStats([]),
                              const SizedBox(height: 32),
                              _buildFilterBar(),
                            ],
                          ),
                        ),
                        SizedBox(height: hPadding),
                        if (memberState is MemberLoading)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(40),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (memberState is MemberLoaded)
                          _buildManagementSection(memberState.members)
                        else if (memberState is MemberError)
                          Center(child: Text('Error: ${memberState.message}'))
                        else
                          _buildManagementSection([]),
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
          'Member Management',
          style: GoogleFonts.inter(
            color: AppTheme.primaryDark,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Column(
        //   crossAxisAlignment: CrossAxisAlignment.start,
        //   children: [
        //     Text(
        //       'Member Management',
        //       style: GoogleFonts.outfit(
        //         fontSize: 28,
        //         fontWeight: FontWeight.bold,
        //         color: AppTheme.primaryDark,
        //       ),
        //     ),
        //     const SizedBox(height: 4),
        //     Text(
        //       'Advanced directory with status and payment tracking.',
        //       style: GoogleFonts.inter(
        //         fontSize: 14,
        //         color: AppTheme.textSecondary,
        //       ),
        //     ),
        //   ],
        // ),
        ElevatedButton.icon(
          onPressed: () => context.push(AppRoutes.adminMembersAdd),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: const Text('Add New Member'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildMemberStats(List<MemberModel> members) {
    final activeCount = members
        .where((m) => m.status?.toLowerCase() == 'active')
        .length;
    final expiredCount = members
        .where((m) => m.status?.toLowerCase() == 'expired')
        .length;

    final now = DateTime.now();
    final newThisMonth = members.where((m) {
      if (m.joinedDate == null) return false;
      try {
        final date = DateTime.parse(m.joinedDate!);
        return date.month == now.month && date.year == now.year;
      } catch (_) {
        return false;
      }
    }).length;

    return GridView.count(
      crossAxisCount: MediaQuery.of(context).size.width > 1200
          ? 4
          : (MediaQuery.of(context).size.width > 700 ? 2 : 1),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 20,
      crossAxisSpacing: 20,
      childAspectRatio: 2.5,
      children: [
        GymStatCard(
          label: 'Total Members',
          value: members.length.toString(),
          icon: Icons.people_rounded,
          color: AppTheme.primaryBlue,
        ),
        GymStatCard(
          label: 'Active',
          value: activeCount.toString(),
          icon: Icons.check_circle_rounded,
          color: const Color(0xFF10B981),
        ),
        GymStatCard(
          label: 'Expired',
          value: expiredCount.toString(),
          icon: Icons.warning_rounded,
          color: const Color(0xFFEF4444),
        ),
        GymStatCard(
          label: 'New This Month',
          value: newThisMonth.toString(),
          icon: Icons.person_add_rounded,
          color: const Color(0xFFF59E0B),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.premiumDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 4,
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search by name, ID or phone...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              _buildActionButton(
                icon: Icons.filter_list_rounded,
                label: 'All Filters',
                onTap: () => _showFilterSheet(),
              ),
              const SizedBox(width: 12),
              _buildActionButton(
                icon: Icons.refresh_rounded,
                label: 'Reset',
                onTap: () => _resetFilters(),
              ),
            ],
          ),
          if (_hasActiveFilters()) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (_filterPlan != 'All')
                  _buildFilterChip(
                    'Plan: $_filterPlan',
                    () => setState(() => _filterPlan = 'All'),
                  ),
                if (_filterStatus != 'All')
                  _buildFilterChip(
                    'Status: $_filterStatus',
                    () => setState(() => _filterStatus = 'All'),
                  ),
                if (_filterGender != 'All')
                  _buildFilterChip(
                    'Gender: $_filterGender',
                    () => setState(() => _filterGender = 'All'),
                  ),
                if (_filterPayment != 'All')
                  _buildFilterChip(
                    'Payment: $_filterPayment',
                    () => setState(() => _filterPayment = 'All'),
                  ),
                if (_filterCheckedIn != null)
                  _buildFilterChip(
                    _filterCheckedIn! ? 'Checked In' : 'Checked Out',
                    () => setState(() => _filterCheckedIn = null),
                  ),
                if (_joinedDateRange != null)
                  _buildFilterChip(
                    'Joined: ${_formatDate(_joinedDateRange!.start)}',
                    () => setState(() => _joinedDateRange = null),
                  ),
                if (_expiryDateRange != null)
                  _buildFilterChip(
                    'Expiry: ${_formatDate(_expiryDateRange!.start)}',
                    () => setState(() => _expiryDateRange = null),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, VoidCallback onDelete) {
    return Chip(
      label: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryBlue,
        ),
      ),
      backgroundColor: AppTheme.primaryBlue.withOpacity(0.08),
      deleteIcon: const Icon(
        Icons.close_rounded,
        size: 14,
        color: AppTheme.primaryBlue,
      ),
      onDeleted: onDelete,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.outlineLight.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppTheme.textSecondary),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _resetFilters() {
    setState(() {
      _searchQuery = '';
      _filterStatus = 'All';
      _filterPlan = 'All';
      _filterGender = 'All';
      _filterPayment = 'All';
      _filterCheckedIn = null;
      _joinedDateRange = null;
      _expiryDateRange = null;
    });
  }

  Widget _buildManagementSection(List<MemberModel> members) {
    // Apply local search and status filters
    final filtered = members.where((m) {
      final name = '${m.user?.firstName ?? ''} ${m.user?.lastName ?? ''}'
          .toLowerCase();
      final query = _searchQuery.toLowerCase();
      final matchesQuery =
          name.contains(query) ||
          (m.membershipNumber.toLowerCase().contains(query)) ||
          (m.user?.phone?.contains(query) ?? false);

      final matchesStatus =
          _filterStatus == 'All' ||
          m.status?.toLowerCase() == _filterStatus.toLowerCase();

      final matchesPlan =
          _filterPlan == 'All' ||
          m.planName?.toLowerCase() == _filterPlan.toLowerCase();

      final matchesGender =
          _filterGender == 'All' ||
          m.user?.gender?.toLowerCase() == _filterGender.toLowerCase();

      final matchesPayment =
          _filterPayment == 'All' ||
          (_filterPayment == 'Paid' && m.status?.toLowerCase() == 'active') ||
          (_filterPayment == 'Pending' && m.status?.toLowerCase() != 'active');

      bool matchesJoined = true;
      if (_joinedDateRange != null && m.joinedDate != null) {
        try {
          final date = DateTime.parse(m.joinedDate!);
          matchesJoined =
              date.isAfter(
                _joinedDateRange!.start.subtract(const Duration(days: 1)),
              ) &&
              date.isBefore(_joinedDateRange!.end.add(const Duration(days: 1)));
        } catch (_) {}
      }

      bool matchesExpiry = true;
      if (_expiryDateRange != null && m.expiryDate != null) {
        try {
          final date = DateTime.parse(m.expiryDate!);
          matchesExpiry =
              date.isAfter(
                _expiryDateRange!.start.subtract(const Duration(days: 1)),
              ) &&
              date.isBefore(_expiryDateRange!.end.add(const Duration(days: 1)));
        } catch (_) {}
      }

      return matchesQuery &&
          matchesStatus &&
          matchesPlan &&
          matchesGender &&
          matchesPayment &&
          matchesJoined &&
          matchesExpiry;
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 60),
          child: Column(
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 48,
                color: AppTheme.textSecondary.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              const Text('No members found matching your filters.'),
            ],
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.symmetric(
          horizontal: BorderSide(
            color: AppTheme.outlineLight.withOpacity(0.5),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'MEMBER LISTING',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  'Showing ${filtered.length} members',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Custom Table Implementation
          LayoutBuilder(
            builder: (context, constraints) {
              final tableWidth = constraints.maxWidth > 1200
                  ? constraints.maxWidth
                  : 1200.0;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    children: [
                      // Header Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 40,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppTheme.outlineLight.withOpacity(0.5),
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: _buildHeaderCell('MEMBER NAME'),
                            ),
                            Expanded(
                              flex: 3,
                              child: _buildHeaderCell('PLAN & ID'),
                            ),
                            Expanded(
                              flex: 2,
                              child: _buildHeaderCell('GENDER'),
                            ),
                            Expanded(
                              flex: 3,
                              child: _buildHeaderCell('JOINED / EXPIRY'),
                            ),
                            Expanded(
                              flex: 2,
                              child: _buildHeaderCell('PAYMENT'),
                            ),
                            Expanded(
                              flex: 2,
                              child: _buildHeaderCell('STATUS'),
                            ),
                            Expanded(child: _buildHeaderCell('ENTRY')),
                            Expanded(
                              flex: 2,
                              child: _buildHeaderCell('ACTIONS'),
                            ),
                          ],
                        ),
                      ),
                      ...filtered.map((m) => _buildMemberTableRow(m)),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: AppTheme.textSecondary.withOpacity(0.8),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildMemberTableRow(MemberModel m) {
    final status = m.status?.toLowerCase() ?? 'inactive';
    final statusColor = (status == 'active')
        ? const Color(0xFF10B981)
        : (status == 'expired'
              ? const Color(0xFFEF4444)
              : const Color(0xFFF59E0B));

    final firstName = m.user?.firstName ?? '';
    final lastName = m.user?.lastName ?? 'User';
    final initials =
        (firstName.isNotEmpty ? firstName[0] : '') +
        (lastName.isNotEmpty ? lastName[0] : '');

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 40),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.outlineLight.withOpacity(0.3)),
        ),
      ),
      child: Row(
        children: [
          // Member Name
          Expanded(
            flex: 4,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFFE2E8F0),
                  child: Text(
                    initials,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${m.user?.firstName ?? ''} ${m.user?.lastName ?? ''}',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    Text(
                      m.user?.phone ?? 'N/A',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Plan
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.planName ?? 'No Plan',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  m.membershipNumber,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppTheme.textSecondary.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          // Gender
          Expanded(
            flex: 2,
            child: Text(
              m.user?.gender ?? 'N/A',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Dates
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Joined: ${_formatStringDate(m.joinedDate)}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Expiry: ${_formatStringDate(m.expiryDate)}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          // Payment Progress
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  height: 6,
                  width: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: status == 'active' ? 1.0 : 0.4,
                    child: Container(
                      decoration: BoxDecoration(
                        color: status == 'active'
                            ? const Color(0xFF10B981)
                            : AppTheme.primaryBlue,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Status
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: statusColor,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Icon(
              m.status?.toLowerCase() == 'active'
                  ? Icons.login_rounded
                  : Icons.logout_rounded,
              size: 18,
              color: m.status?.toLowerCase() == 'active'
                  ? const Color(0xFF10B981)
                  : AppTheme.textSecondary.withOpacity(0.5),
            ),
          ),
          // Actions
          Expanded(
            flex: 2,
            child: Row(
              children: [
                _buildTableActionButton(Icons.visibility_outlined, () {}),
                const SizedBox(width: 8),
                _buildTableActionButton(Icons.edit_outlined, () {
                  context.push('${AppRoutes.adminMembers}/${m.id}/edit');
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableActionButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.outlineLight.withOpacity(0.5)),
        ),
        child: Icon(icon, size: 16, color: AppTheme.textSecondary),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
          height: MediaQuery.of(context).size.height * 0.85,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.outlineLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Filter Options',
                        style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      Text(
                        'Refine your member listing',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  _buildCloseButton(context),
                ],
              ),
              const SizedBox(height: 32),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildFilterSection(
                      'MEMBERSHIP TYPE',
                      [
                        'All',
                        'Premium Annual',
                        'Standard Monthly',
                        'Basic Monthly',
                        'Gold Lifetime',
                      ],
                      _filterPlan,
                      (v) => setSheetState(() => _filterPlan = v!),
                    ),
                    _buildFilterSection(
                      'GENDER',
                      ['All', 'Male', 'Female', 'Other'],
                      _filterGender,
                      (v) => setSheetState(() => _filterGender = v!),
                    ),
                    _buildFilterSection(
                      'ACCOUNT STATUS',
                      ['All', 'Active', 'Expired', 'Frozen'],
                      _filterStatus,
                      (v) => setSheetState(() => _filterStatus = v!),
                    ),
                    _buildFilterSection(
                      'PAYMENT STATUS',
                      ['All', 'Paid', 'Pending'],
                      _filterPayment,
                      (v) => setSheetState(() => _filterPayment = v!),
                    ),
                    const SizedBox(height: 16),
                    _buildFilterHeader('ENTRY STATUS'),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildChoiceChip(
                            'All Status',
                            _filterCheckedIn == null,
                            () => setSheetState(() => _filterCheckedIn = null),
                          ),
                          const SizedBox(width: 8),
                          _buildChoiceChip(
                            'Checked In',
                            _filterCheckedIn == true,
                            () => setSheetState(() => _filterCheckedIn = true),
                          ),
                          const SizedBox(width: 8),
                          _buildChoiceChip(
                            'Checked Out',
                            _filterCheckedIn == false,
                            () => setSheetState(() => _filterCheckedIn = false),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildDateRangePickerSection(
                      'JOINED DATE RANGE',
                      _joinedDateRange,
                      (range) => setSheetState(() => _joinedDateRange = range),
                    ),
                    const SizedBox(height: 16),
                    _buildDateRangePickerSection(
                      'EXPIRY DATE RANGE',
                      _expiryDateRange,
                      (range) => setSheetState(() => _expiryDateRange = range),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildFilterActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.outlineLight.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: const Icon(Icons.close_rounded, size: 20),
        onPressed: () => Navigator.pop(context),
        color: AppTheme.primaryDark,
      ),
    );
  }

  Widget _buildFilterHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w900,
        color: AppTheme.textSecondary,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildFilterActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextButton(
            onPressed: () {
              _resetFilters();
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Reset Filters',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: const Color(0xFFEF4444),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 3,
          child: ElevatedButton(
            onPressed: () {
              setState(() {});
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Apply Filters',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateRangePickerSection(
    String title,
    DateTimeRange? range,
    Function(DateTimeRange?) onSelected,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFilterHeader(title),
        const SizedBox(height: 12),
        InkWell(
          onTap: () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              initialDateRange: range,
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: AppTheme.primaryBlue,
                      // onPrimary: Colors.white,
                      onSurface: AppTheme.primaryDark,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            onSelected(picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.outlineLight.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.outlineLight.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 18,
                  color: AppTheme.primaryBlue,
                ),
                const SizedBox(width: 12),
                Text(
                  range == null
                      ? 'Select Date Range'
                      : '${_formatDate(range.start)} - ${_formatDate(range.end)}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: range == null
                        ? AppTheme.textSecondary
                        : AppTheme.primaryDark,
                    fontWeight: range == null
                        ? FontWeight.normal
                        : FontWeight.w600,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.expand_more_rounded,
                  size: 20,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterSection(
    String title,
    List<String> options,
    String currentValue,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.outlineLight.withOpacity(0.5)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: currentValue,
              items: options
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChoiceChip(String label, bool isSelected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppTheme.primaryBlue.withOpacity(0.12),
      labelStyle: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: isSelected ? AppTheme.primaryBlue : AppTheme.textSecondary,
      ),
    );
  }

  bool _hasActiveFilters() {
    return _filterPlan != 'All' ||
        _filterStatus != 'All' ||
        _filterGender != 'All' ||
        _filterPayment != 'All' ||
        _filterCheckedIn != null ||
        _joinedDateRange != null ||
        _expiryDateRange != null;
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_getMonthName(date.month)} ${date.year}';
  }

  String _formatStringDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return _formatDate(date);
    } catch (_) {
      return dateStr;
    }
  }

  String _getMonthName(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[month - 1];
  }
}
