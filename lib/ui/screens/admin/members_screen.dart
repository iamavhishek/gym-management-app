import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_management_app/core/config/routes.dart';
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
  String _filterGender = 'All';
  String _filterStatus = 'All';
  String _filterPayment = 'All';
  bool?
  _filterCheckedIn; // null = All, true = Checked In, false = Not Checked In
  DateTimeRange? _joinedDateRange;
  DateTimeRange? _expiryDateRange;

  // Dummy Data for demonstration
  final List<Map<String, dynamic>> _dummyMembers = [
    {
      'id': '1',
      'name': 'Jane Doe',
      'initials': 'JD',
      'idNumber': 'MEM-2026-001',
      'plan': 'Premium Annual',
      'joinedDate': DateTime(2026, 1, 15),
      'expiryDate': DateTime(2027, 1, 15),
      'status': 'Active',
      'gender': 'Female',
      'payment': 'Paid',
      'checkedIn': true,
      'phone': '9876543210',
    },
    {
      'id': '2',
      'name': 'Steve Miller',
      'initials': 'SM',
      'idNumber': 'MEM-2026-002',
      'plan': 'Standard Monthly',
      'joinedDate': DateTime(2026, 2, 10),
      'expiryDate': DateTime(2026, 3, 10),
      'status': 'Active',
      'gender': 'Male',
      'payment': 'Paid',
      'checkedIn': false,
      'phone': '9812345678',
    },
    {
      'id': '3',
      'name': 'Riley Brown',
      'initials': 'RB',
      'idNumber': 'MEM-2026-003',
      'plan': 'Basic Monthly',
      'joinedDate': DateTime(2026, 2, 5),
      'expiryDate': DateTime(2026, 2, 20),
      'status': 'Expired',
      'gender': 'Male',
      'payment': 'Pending',
      'checkedIn': false,
      'phone': '9845678901',
    },
    {
      'id': '4',
      'name': 'Alice Cooper',
      'initials': 'AC',
      'idNumber': 'MEM-2026-004',
      'plan': 'Gold Lifetime',
      'joinedDate': DateTime(2025, 12),
      'expiryDate': DateTime(2035, 12),
      'status': 'Active',
      'gender': 'Female',
      'payment': 'Paid',
      'checkedIn': true,
      'phone': '9823456789',
    },
    {
      'id': '5',
      'name': 'Bob Wilson',
      'initials': 'BW',
      'idNumber': 'MEM-2026-005',
      'plan': 'Standard Monthly',
      'joinedDate': DateTime(2026, 1, 20),
      'expiryDate': DateTime(2026, 1, 30),
      'status': 'Expired',
      'gender': 'Male',
      'payment': 'Paid',
      'checkedIn': false,
      'phone': '9819876543',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8FAFC),
      child: _buildBody(),
    );
  }

  Widget _buildBody() {
    final filteredMembers = _getFilteredMembers();
    final hPadding = MediaQuery.of(context).size.width > 900 ? 40.0 : 20.0;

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
                _buildMemberStats(filteredMembers),
                const SizedBox(height: 32),
                _buildFilterBar(),
              ],
            ),
          ),
          SizedBox(height: hPadding),
          _buildManagementSection(filteredMembers),
        ],
      ),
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

  Widget _buildMemberStats(List<Map<String, dynamic>> members) {
    final activeCount = members.where((m) => m['status'] == 'Active').length;
    final checkedInCount = members.where((m) => m['checkedIn'] == true).length;
    final pendingPayment = members
        .where((m) => m['payment'] == 'Pending')
        .length;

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
          label: 'Total Filtered',
          value: members.length.toString(),
          icon: Icons.people_rounded,
          color: AppTheme.primaryBlue,
        ),
        GymStatCard(
          label: 'Currently Active',
          value: activeCount.toString(),
          icon: Icons.check_circle_rounded,
          color: const Color(0xFF10B981),
        ),
        GymStatCard(
          label: 'Present Today',
          value: checkedInCount.toString(),
          icon: Icons.login_rounded,
          color: AppTheme.primaryBlue,
        ),
        GymStatCard(
          label: 'Pending Dues',
          value: pendingPayment.toString(),
          icon: Icons.account_balance_wallet_rounded,
          color: const Color(0xFFEF4444),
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
                if (_filterGender != 'All')
                  _buildFilterChip(
                    'Gender: $_filterGender',
                    () => setState(() => _filterGender = 'All'),
                  ),
                if (_filterStatus != 'All')
                  _buildFilterChip(
                    'Status: $_filterStatus',
                    () => setState(() => _filterStatus = 'All'),
                  ),
                if (_filterPayment != 'All')
                  _buildFilterChip(
                    'Payment: $_filterPayment',
                    () => setState(() => _filterPayment = 'All'),
                  ),
                if (_filterCheckedIn != null)
                  _buildFilterChip(
                    _filterCheckedIn! ? 'Checked In' : 'Not Checked In',
                    () => setState(() => _filterCheckedIn = null),
                  ),
                if (_joinedDateRange != null)
                  _buildFilterChip(
                    'Joined: Range Set',
                    () => setState(() => _joinedDateRange = null),
                  ),
                if (_expiryDateRange != null)
                  _buildFilterChip(
                    'Expiry: Range Set',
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

  Widget _buildManagementSection(List<Map<String, dynamic>> members) {
    if (members.isEmpty) {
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
                  'Showing ${members.length} members',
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
                      ...members.map((m) => _buildMemberTableRow(m)),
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

  Widget _buildMemberTableRow(Map<String, dynamic> m) {
    final statusColor = (m['status'] == 'Active')
        ? const Color(0xFF10B981)
        : (m['status'] == 'Expired'
              ? const Color(0xFFEF4444)
              : const Color(0xFFF59E0B));

    final paymentStatus = m['payment'].toString().toUpperCase();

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
                    m['initials'].toString(),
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
                      m['name'].toString(),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    Text(
                      m['phone'].toString(),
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
                  m['plan'].toString(),
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  m['idNumber'].toString(),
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
              m['gender'].toString(),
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
                  'Joined: ${_formatDate(m['joinedDate'] as DateTime)}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Expiry: ${_formatDate(m['expiryDate'] as DateTime)}',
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
                    widthFactor: paymentStatus == 'PAID' ? 1.0 : 0.4,
                    child: Container(
                      decoration: BoxDecoration(
                        color: paymentStatus == 'PAID'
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
                    m['status'].toString().toUpperCase(),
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
          // Entry
          Expanded(
            child: Icon(
              m['checkedIn'] == true
                  ? Icons.login_rounded
                  : Icons.logout_rounded,
              size: 18,
              color: m['checkedIn'] == true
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
                  context.push('${AppRoutes.adminMembers}/${m['id']}/edit');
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

  // Logic Helpers
  List<Map<String, dynamic>> _getFilteredMembers() {
    return List<Map<String, dynamic>>.from(_dummyMembers).where((m) {
      final name = m['name']?.toString().toLowerCase() ?? '';
      final idNumber = m['idNumber']?.toString().toLowerCase() ?? '';
      final search = _searchQuery.toLowerCase();

      final matchesSearch = name.contains(search) || idNumber.contains(search);
      final matchesPlan = _filterPlan == 'All' || m['plan'] == _filterPlan;
      final matchesGender =
          _filterGender == 'All' || m['gender'] == _filterGender;
      final matchesStatus =
          _filterStatus == 'All' || m['status'] == _filterStatus;
      final matchesPayment =
          _filterPayment == 'All' || m['payment'] == _filterPayment;
      final matchesChecked =
          _filterCheckedIn == null || m['checkedIn'] == _filterCheckedIn;

      bool matchesJoined = true;
      if (_joinedDateRange != null) {
        final date = m['joinedDate'] as DateTime;
        matchesJoined =
            date.isAfter(
              _joinedDateRange!.start.subtract(const Duration(days: 1)),
            ) &&
            date.isBefore(_joinedDateRange!.end.add(const Duration(days: 1)));
      }

      bool matchesExpiry = true;
      if (_expiryDateRange != null) {
        final date = m['expiryDate'] as DateTime;
        matchesExpiry =
            date.isAfter(
              _expiryDateRange!.start.subtract(const Duration(days: 1)),
            ) &&
            date.isBefore(_expiryDateRange!.end.add(const Duration(days: 1)));
      }

      return matchesSearch &&
          matchesPlan &&
          matchesGender &&
          matchesStatus &&
          matchesPayment &&
          matchesChecked &&
          matchesJoined &&
          matchesExpiry;
    }).toList();
  }

  bool _hasActiveFilters() {
    return _filterPlan != 'All' ||
        _filterGender != 'All' ||
        _filterStatus != 'All' ||
        _filterPayment != 'All' ||
        _filterCheckedIn != null ||
        _joinedDateRange != null ||
        _expiryDateRange != null;
  }

  void _resetFilters() {
    setState(() {
      _filterPlan = 'All';
      _filterGender = 'All';
      _filterStatus = 'All';
      _filterPayment = 'All';
      _filterCheckedIn = null;
      _joinedDateRange = null;
      _expiryDateRange = null;
    });
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_getMonthName(date.month)} ${date.year}';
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
