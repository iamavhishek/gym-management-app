import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_management_app/core/blocs/trainer/trainer_bloc.dart';
import 'package:gym_management_app/core/blocs/trainer/trainer_event.dart';
import 'package:gym_management_app/core/blocs/trainer/trainer_state.dart';
import 'package:gym_management_app/core/config/routes.dart';
import 'package:gym_management_app/core/models/trainer_model.dart';
import 'package:gym_management_app/ui/config/theme.dart';
import 'package:gym_management_app/ui/widgets/admin_top_bar.dart';
import 'package:gym_management_app/ui/widgets/gym_stat_card.dart';

class TrainersScreen extends StatefulWidget {
  const TrainersScreen({super.key});

  @override
  State<TrainersScreen> createState() => _TrainersScreenState();
}

class _TrainersScreenState extends State<TrainersScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TrainerBloc>().add(const FetchTrainers());
  }

  @override
  Widget build(BuildContext context) {
    final hPadding = MediaQuery.of(context).size.width > 900 ? 40.0 : 20.0;

    return Material(
      color: const Color(0xFFF8FAFC),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AdminTopBar(searchHint: 'Search trainers...'),
                  const SizedBox(height: 32),
                  _buildStatCards(),
                  const SizedBox(height: 40),
                  _buildHeader(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            _buildTrainersSection(hPadding),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCards() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1200
            ? 3
            : (constraints.maxWidth > 800 ? 2 : 1);
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: constraints.maxWidth > 1200 ? 3.2 : 2.8,
          children: const [
            GymStatCard(
              label: 'Total Trainers',
              value: '24',
              icon: Icons.people_alt_rounded,
              growth: '+2 this month',
            ),
            GymStatCard(
              label: 'Active Now',
              value: '18',
              icon: Icons.bolt_rounded,
              growth: '75% occupancy',
              color: AppTheme.primaryBlue,
            ),
            GymStatCard(
              label: 'Classes Today',
              value: '42',
              icon: Icons.calendar_today_rounded,
              growth: '8 sessions left',
              color: AppTheme.primaryBlue,
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trainer Management',
                  style: GoogleFonts.outfit(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Manage your expert coaching staff and their specialties.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                _buildOutlineButton(
                  icon: Icons.filter_list_rounded,
                  label: 'Filter',
                  onPressed: () {},
                ),
                const SizedBox(width: 8),
                _buildOutlineButton(
                  icon: Icons.file_upload_outlined,
                  label: 'Export',
                  onPressed: () {},
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.adminTrainersAdd),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                  label: const Text('Add New Trainer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOutlineButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16, color: AppTheme.textMain),
      label: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.textMain,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        side: BorderSide(color: AppTheme.outlineLight.withOpacity(0.8)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        backgroundColor: Colors.white,
      ),
    );
  }

  Widget _buildTrainersSection(double hPadding) {
    return BlocBuilder<TrainerBloc, TrainerState>(
      builder: (context, state) {
        if (state is TrainerLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 100),
              child: CircularProgressIndicator(),
            ),
          );
        } else if (state is TrainerLoaded) {
          return _buildTrainersTable(state.trainers, hPadding);
        } else if (state is TrainerError) {
          return Center(child: Text('Error: ${state.message}'));
        } else {
          // Empty or Initial state
          return _buildTrainersTable([], hPadding);
        }
      },
    );
  }

  Widget _buildTrainersTable(List<TrainerModel> trainers, double hPadding) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double minTableWidth = 1000;
        final bool isHorizontalScrollNeeded =
            constraints.maxWidth < minTableWidth;

        return Container(
          width: double.infinity,
          margin: EdgeInsets.symmetric(horizontal: hPadding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.outlineLight.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: isHorizontalScrollNeeded
                      ? minTableWidth
                      : constraints.maxWidth,
                  child: Column(
                    children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 20,
                          horizontal: 24,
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
                              flex: 3,
                              child: _buildTableHeaderCell('PROFILE'),
                            ),
                            Expanded(
                              flex: 2,
                              child: _buildTableHeaderCell('SPECIALTY'),
                            ),
                            Expanded(
                              flex: 3,
                              child: _buildTableHeaderCell('CONTACT'),
                            ),
                            Expanded(
                              flex: 2,
                              child: _buildTableHeaderCell('STATUS'),
                            ),
                            Expanded(
                              flex: 2,
                              child: _buildTableHeaderCell('ASSIGNED MEMBERS'),
                            ),
                            Expanded(
                              // flex: 1,
                              child: _buildTableHeaderCell('ACTIONS'),
                            ),
                          ],
                        ),
                      ),
                      // Table Rows
                      if (trainers.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 60),
                          child: Text('No trainers found'),
                        )
                      else
                        ...trainers.map((trainer) => _buildTrainerRow(trainer)),
                    ],
                  ),
                ),
              ),

              // Pagination Placeholder (as seen in image)
              _buildPagination(trainers.length),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTableHeaderCell(String label) {
    return Text(
      label,
      style: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: AppTheme.textSecondary.withOpacity(0.7),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildTrainerRow(TrainerModel trainer) {
    return InkWell(
      onTap: () => context.push('${AppRoutes.adminTrainers}/${trainer.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppTheme.outlineLight.withOpacity(0.3)),
          ),
        ),
        child: Row(
          children: [
            // Profile
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                    backgroundImage:
                        (trainer.profileImage != null &&
                            trainer.profileImage!.isNotEmpty)
                        ? NetworkImage(trainer.profileImage!)
                        : null,
                    child:
                        (trainer.profileImage == null ||
                            trainer.profileImage!.isEmpty)
                        ? Text(
                            trainer.firstName[0],
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${trainer.firstName} ${trainer.lastName}',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      Text(
                        'Expert Level', // Placeholder as per design
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Specialty
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    trainer.specialization,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMain,
                    ),
                  ),
                ),
              ),
            ),
            // Contact
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${trainer.firstName.toLowerCase()}.${trainer.lastName[0].toLowerCase()}@fitpulse.com',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textMain,
                    ),
                  ),
                  Text(
                    '+1 555-0101', // Placeholder
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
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
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircleAvatar(
                          radius: 3,
                          backgroundColor: AppTheme.primaryBlue,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Active',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Assigned Members
            Expanded(
              flex: 2,
              child: Text(
                '${trainer.activeClientsCount}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
            // Actions
            const Expanded(
              // flex: 1,
              child: Row(
                children: [
                  Icon(
                    Icons.more_vert_rounded,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPagination(int totalCount) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Showing ${totalCount > 4 ? 4 : totalCount} of $totalCount trainers',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary,
            ),
          ),
          Row(
            children: [
              _buildPageArrow(Icons.chevron_left_rounded, false),
              const SizedBox(width: 8),
              _buildPageNumber('1', true),
              const SizedBox(width: 8),
              _buildPageNumber('2', false),
              const SizedBox(width: 8),
              _buildPageNumber('3', false),
              const SizedBox(width: 8),
              _buildPageArrow(Icons.chevron_right_rounded, true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPageNumber(String number, bool active) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? AppTheme.primaryBlue : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: active ? null : Border.all(color: AppTheme.outlineLight),
      ),
      child: Text(
        number,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: active ? Colors.white : AppTheme.textMain,
        ),
      ),
    );
  }

  Widget _buildPageArrow(IconData icon, bool enabled) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.outlineLight),
      ),
      child: Icon(
        icon,
        size: 20,
        color: enabled
            ? AppTheme.textMain
            : AppTheme.textSecondary.withOpacity(0.5),
      ),
    );
  }
}
