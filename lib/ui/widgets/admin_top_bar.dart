import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_management_app/ui/config/theme.dart';

class AdminTopBar extends StatelessWidget {
  final String searchHint;
  final ValueChanged<String>? onSearch;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final bool showSearch;
  final String? title;

  const AdminTopBar({
    super.key,
    this.searchHint = 'Search data, members...',
    this.onSearch,
    this.onNotificationTap,
    this.onProfileTap,
    this.showSearch = true,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (MediaQuery.of(context).size.width < 900)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
        Expanded(
          child: showSearch
              ? Container(
                  height: 48,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.outlineLight.withOpacity(0.5),
                    ),
                  ),
                  child: TextField(
                    onChanged: onSearch,
                    decoration: InputDecoration(
                      hintText: searchHint,
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppTheme.textSecondary,
                        size: 20,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      hintStyle: GoogleFonts.inter(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                )
              : title != null
              ? Text(
                  title!,
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                    letterSpacing: -0.5,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 16),
        _buildIconAction(
          Icons.notifications_none_rounded,
          onTap: onNotificationTap,
          hasBadge: true,
        ),
        const SizedBox(width: 16),
        _buildUserAccess(context, onTap: onProfileTap),
      ],
    );
  }

  Widget _buildIconAction(
    IconData icon, {
    required VoidCallback? onTap,
    bool hasBadge = false,
  }) {
    return Stack(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.outlineLight.withOpacity(0.5)),
            ),
            child: Icon(icon, size: 20, color: AppTheme.textMain),
          ),
        ),
        if (hasBadge)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFFEF4444),
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUserAccess(
    BuildContext context, {
    required VoidCallback? onTap,
  }) {
    final isWide = MediaQuery.of(context).size.width > 600;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          if (isWide)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Alex Rivera',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppTheme.primaryDark,
                  ),
                ),
                Text(
                  'ADMIN MANAGER',
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.1)),
            ),
            child: const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFE2E8F0),
              backgroundImage: NetworkImage(
                'https://i.pravatar.cc/150?u=alex_rivera',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
