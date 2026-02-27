import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_management_app/core/blocs/gym/gym_bloc.dart';
import 'package:gym_management_app/core/blocs/gym/gym_event.dart';
import 'package:gym_management_app/core/blocs/gym/gym_state.dart';
import 'package:gym_management_app/core/models/gym_model.dart';
import 'package:gym_management_app/ui/config/theme.dart';

class GymSelector extends StatelessWidget {
  const GymSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GymBloc, GymState>(
      builder: (context, state) {
        return state.maybeWhen(
          loaded: (List<GymModel> availableGyms, GymModel? selectedGym) =>
              _buildSelector(
                context,
                availableGyms,
                selectedGym,
              ),
          needsSelection: (List<GymModel> availableGyms) => _buildSelector(
            context,
            availableGyms,
            null,
            isSelectionRequired: true,
          ),
          orElse: () => const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildSelector(
    BuildContext context,
    List<GymModel> gyms,
    GymModel? selected, {
    bool isSelectionRequired = false,
  }) {
    return InkWell(
      onTap: () => _showSwitchDialog(context, gyms),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelectionRequired
              ? const Color(0xFFEF4444).withOpacity(0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelectionRequired
                ? const Color(0xFFEF4444)
                : AppTheme.outlineLight.withOpacity(0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.business_rounded,
                size: 16,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(
                selected?.name ?? 'Select Gym',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryDark,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  void _showSwitchDialog(BuildContext context, List<GymModel> gyms) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Switch Gym',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 300,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: gyms.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final gym = gyms[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                  child: Text(
                    gym.name[0],
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  gym.name,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  gym.address ?? '',
                  style: GoogleFonts.inter(fontSize: 12),
                ),
                onTap: () {
                  context.read<GymBloc>().add(GymEvent.switchGym(gym));
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
