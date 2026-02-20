import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_management_app/ui/config/theme.dart';

class LiveActivityWidget extends StatelessWidget {
  const LiveActivityWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'LIVE ACTIVITY',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryDark,
                letterSpacing: 0.5,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'View All',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildActivityItem(
          'Marcus Johnson',
          'Check-in • Front Desk',
          '2m ago',
          Icons.login_rounded,
          const Color(0xFF10B981),
        ),
        _buildActivityItem(
          'Sarah Jenkins',
          'New Membership • Gold Plan',
          '14m ago',
          Icons.person_add_rounded,
          AppTheme.primaryBlue,
        ),
        _buildActivityItem(
          'Derrick Wu',
          'Membership Expiring • Alert sent',
          '45m ago',
          Icons.warning_amber_rounded,
          const Color(0xFFEF4444),
        ),
        _buildActivityItem(
          'Elena Gilbert',
          'Recurring Payment • \$85.00',
          '1h ago',
          Icons.payments_outlined,
          const Color(0xFF10B981),
        ),
        _buildActivityItem(
          'Michael Smith',
          'Check-out • Exit A',
          '2h ago',
          Icons.logout_rounded,
          AppTheme.textSecondary,
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.primaryBlue.withOpacity(0.1),
            ),
          ),
          child: Column(
            children: [
              Text(
                'PEAK HOUR ALERT',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryBlue,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Expected high traffic in 45 mins. Ensure 2 trainers are on deck.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textMain,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(
    String name,
    String action,
    String time,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
                Text(
                  action,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
