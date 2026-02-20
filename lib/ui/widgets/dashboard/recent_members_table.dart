import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_management_app/ui/config/theme.dart';

class RecentMembersTable extends StatelessWidget {
  const RecentMembersTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'RECENT MEMBERS',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryDark,
                letterSpacing: 0.5,
              ),
            ),
            Row(
              children: [
                _buildActionButton(Icons.filter_list_rounded),
                const SizedBox(width: 8),
                _buildActionButton(Icons.download_rounded),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Header Row
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppTheme.outlineLight.withOpacity(0.5)),
            ),
          ),
          child: Row(
            children: [
              Expanded(flex: 4, child: _buildHeaderCell('MEMBER NAME')),
              Expanded(flex: 3, child: _buildHeaderCell('PLAN')),
              Expanded(flex: 3, child: _buildHeaderCell('JOINED DATE')),
              Expanded(flex: 2, child: _buildHeaderCell('STATUS')),
              Expanded(flex: 2, child: _buildHeaderCell('PAYMENT')),
            ],
          ),
        ),
        // Data Rows
        _buildMemberRow(
          'Jane Doe',
          'JD',
          'Premium Annual',
          'Feb 20, 2026',
          'ACTIVE',
          const Color(0xFF10B981),
          'PAID',
        ),
        _buildMemberRow(
          'Steve Miller',
          'SM',
          'Standard Monthly',
          'Feb 18, 2026',
          'ACTIVE',
          const Color(0xFF10B981),
          'PAID',
        ),
        _buildMemberRow(
          'Riley Brown',
          'RB',
          'Basic Monthly',
          'Feb 15, 2026',
          'PENDING',
          const Color(0xFFF59E0B),
          'DUE',
        ),
        _buildMemberRow(
          'Alice Cooper',
          'AC',
          'Gold Lifetime',
          'Feb 12, 2026',
          'ACTIVE',
          const Color(0xFF10B981),
          'PAID',
        ),
        _buildMemberRow(
          'Bob Wilson',
          'BW',
          'Standard Monthly',
          'Feb 10, 2026',
          'EXPIRED',
          const Color(0xFFEF4444),
          'UNPAID',
        ),
      ],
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

  Widget _buildMemberRow(
    String name,
    String initials,
    String plan,
    String joinedDate,
    String status,
    Color statusColor,
    String paymentStatus,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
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
                  radius: 16,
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
                Text(
                  name,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ],
            ),
          ),
          // Plan
          Expanded(
            flex: 3,
            child: Text(
              plan,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Joined Date
          Expanded(
            flex: 3,
            child: Text(
              joinedDate,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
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
                    status,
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
          // Payment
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
                    widthFactor: paymentStatus == 'PAID'
                        ? 1.0
                        : (paymentStatus == 'DUE' ? 0.4 : 0.1),
                    child: Container(
                      decoration: BoxDecoration(
                        color: paymentStatus == 'PAID'
                            ? const Color(0xFF10B981)
                            : (paymentStatus == 'DUE'
                                  ? AppTheme.primaryBlue
                                  : const Color(0xFFF43F5E)),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.outlineLight.withOpacity(0.5)),
      ),
      child: IconButton(
        icon: Icon(icon, size: 18, color: AppTheme.textSecondary),
        onPressed: () {},
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      ),
    );
  }
}
