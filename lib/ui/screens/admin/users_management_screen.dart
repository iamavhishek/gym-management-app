import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_management_app/core/blocs/gym/gym_bloc.dart';
import 'package:gym_management_app/core/blocs/gym/gym_state.dart';
import 'package:gym_management_app/core/blocs/user_management/customer/customer_bloc.dart';
import 'package:gym_management_app/core/blocs/user_management/manager/manager_bloc.dart';
import 'package:gym_management_app/core/blocs/user_management/trainer/trainer_management_bloc.dart';
import 'package:gym_management_app/core/models/user_model.dart';
import 'package:gym_management_app/ui/config/theme.dart';
import 'package:gym_management_app/ui/screens/admin/add_member_screen.dart';
import 'package:gym_management_app/ui/widgets/admin_top_bar.dart';

class UsersManagementScreen extends StatefulWidget {
  const UsersManagementScreen({super.key});

  @override
  State<UsersManagementScreen> createState() => _UsersManagementScreenState();
}

class _UsersManagementScreenState extends State<UsersManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void _loadData() {
    context.read<ManagerBloc>().add(const FetchManagers());
    context.read<TrainerManagementBloc>().add(const FetchTrainers());
    context.read<CustomerBloc>().add(const FetchCustomers());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hPadding = MediaQuery.of(context).size.width > 900 ? 40.0 : 20.0;

    return MultiBlocListener(
      listeners: [
        BlocListener<ManagerBloc, ManagerState>(
          listener: (context, state) {
            if (state is ManagerSuccess) {
              _showSnackBar(state.message, Colors.green);
              _loadData();
            } else if (state is ManagerError) {
              _showSnackBar(state.message, Colors.red);
            }
          },
        ),
        BlocListener<TrainerManagementBloc, TrainerManagementState>(
          listener: (context, state) {
            if (state is TrainerManagementSuccess) {
              _showSnackBar(state.message, Colors.green);
              _loadData();
            } else if (state is TrainerManagementError) {
              _showSnackBar(state.message, Colors.red);
            }
          },
        ),
        BlocListener<CustomerBloc, CustomerState>(
          listener: (context, state) {
            if (state is CustomerSuccess) {
              _showSnackBar(state.message, Colors.green);
              _loadData();
            } else if (state is CustomerError) {
              _showSnackBar(state.message, Colors.red);
            }
          },
        ),
      ],
      child: BlocConsumer<GymBloc, GymState>(
        listener: (context, state) {
          state.whenOrNull(
            loaded: (availableGyms, selectedGym) {
              if (selectedGym != null) {
                _loadData();
              }
            },
          );
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: state.maybeWhen(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (message) => Center(child: Text('Error: $message')),
              needsSelection: (availableGyms) => const Center(
                child: Text('Please select a gym from the top bar.'),
              ),
              loaded: (availableGyms, selectedGym) {
                if (selectedGym == null) {
                  return const Center(child: Text('No gym selected.'));
                }
                return _buildContent(hPadding, selectedGym.id.toString());
              },
              orElse: () => const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildContent(double hPadding, String gymId) {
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
                const AdminTopBar(searchHint: 'Search users...'),
                const SizedBox(height: 32),
                _buildHeader(),
                const SizedBox(height: 24),
                _buildTabSelection(),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildTabContent(hPadding),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'User Management',
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryDark,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Manage managers, trainers, and customers across your gym.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () => _navigateToAddUser(),
          icon: const Icon(Icons.add_rounded, size: 20, color: Colors.white),
          label: Text(
            'Add User',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  void _navigateToAddUser() {
    final role = _tabController.index == 0
        ? 'manager'
        : (_tabController.index == 1 ? 'trainer' : 'customer');

    if (role == 'customer') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AddMemberScreen()),
      ).then((_) => _loadData());
    } else {
      _showAddUserDialog(role);
    }
  }

  void _showAddUserDialog(String role, {UserModel? user}) {
    if (role == 'customer') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => AddMemberScreen(user: user)),
      ).then((_) => _loadData());
      return;
    }

    final firstNameController = TextEditingController(text: user?.firstName);
    final lastNameController = TextEditingController(text: user?.lastName);
    final emailController = TextEditingController(text: user?.email);
    final phoneController = TextEditingController(text: user?.phone);
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(user == null ? 'Add New $role' : 'Edit $role'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: firstNameController,
                decoration: const InputDecoration(labelText: 'First Name'),
              ),
              TextField(
                controller: lastNameController,
                decoration: const InputDecoration(labelText: 'Last Name'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                enabled: user == null,
              ),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              if (user == null)
                TextField(
                  controller: passwordController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final data = {
                'firstName': firstNameController.text,
                'lastName': lastNameController.text,
                'email': emailController.text,
                'phone': phoneController.text,
              };
              if (user == null) {
                data['password'] = passwordController.text;
              }

              if (user == null) {
                if (role == 'manager') {
                  context.read<ManagerBloc>().add(CreateManager(data: data));
                } else if (role == 'trainer') {
                  context.read<TrainerManagementBloc>().add(
                    CreateTrainer(data: data),
                  );
                } else if (role == 'customer') {
                  context.read<CustomerBloc>().add(CreateCustomer(data: data));
                }
              } else {
                if (role == 'manager') {
                  context.read<ManagerBloc>().add(
                    UpdateManager(userId: user.id.toString(), data: data),
                  );
                } else if (role == 'trainer') {
                  context.read<TrainerManagementBloc>().add(
                    UpdateTrainer(userId: user.id.toString(), data: data),
                  );
                } else if (role == 'customer') {
                  context.read<CustomerBloc>().add(
                    UpdateCustomer(userId: user.id.toString(), data: data),
                  );
                }
              }
              Navigator.pop(context);
            },
            child: Text(user == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(UserModel user, String roleType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $roleType'),
        content: Text(
          'Are you sure you want to delete ${user.firstName}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (roleType == 'manager') {
                context.read<ManagerBloc>().add(
                  DeleteManager(userId: user.id.toString()),
                );
              } else if (roleType == 'trainer') {
                context.read<TrainerManagementBloc>().add(
                  DeleteTrainer(userId: user.id.toString()),
                );
              } else if (roleType == 'customer') {
                context.read<CustomerBloc>().add(
                  DeleteCustomer(userId: user.id.toString()),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSelection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineLight.withOpacity(0.5)),
      ),
      padding: const EdgeInsets.all(6),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: AppTheme.primaryBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppTheme.textSecondary,
        labelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        onTap: (index) => setState(() {}),
        tabs: const [
          Tab(text: 'Managers'),
          Tab(text: 'Trainers'),
          Tab(text: 'Customers'),
        ],
      ),
    );
  }

  Widget _buildTabContent(double hPadding) {
    return [
      _buildManagersList(hPadding),
      _buildTrainersList(hPadding),
      _buildCustomersList(hPadding),
    ][_tabController.index];
  }

  Widget _buildManagersList(double hPadding) {
    return BlocBuilder<ManagerBloc, ManagerState>(
      builder: (context, state) {
        if (state is ManagerLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is ManagerLoaded) {
          return _buildUsersTable(state.managers, hPadding, 'manager');
        } else if (state is ManagerError) {
          return Center(child: Text('Error: ${state.message}'));
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildTrainersList(double hPadding) {
    return BlocBuilder<TrainerManagementBloc, TrainerManagementState>(
      builder: (context, state) {
        if (state is TrainerManagementLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is TrainerManagementLoaded) {
          return _buildUsersTable(state.trainers, hPadding, 'trainer');
        } else if (state is TrainerManagementError) {
          return Center(child: Text('Error: ${state.message}'));
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCustomersList(double hPadding) {
    return BlocBuilder<CustomerBloc, CustomerState>(
      builder: (context, state) {
        if (state is CustomerLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is CustomerLoaded) {
          return _buildUsersTable(state.customers, hPadding, 'customer');
        } else if (state is CustomerError) {
          return Center(child: Text('Error: ${state.message}'));
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildUsersTable(
    List<UserModel> users,
    double hPadding,
    String roleType,
  ) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: hPadding),
      decoration: AppTheme.premiumDecoration(),
      child: Column(
        children: [
          _buildTableHeader(),
          if (users.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 60),
              child: Text(
                'No ${roleType}s found',
                style: GoogleFonts.inter(color: AppTheme.textSecondary),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: users.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: AppTheme.outlineLight.withOpacity(0.3),
              ),
              itemBuilder: (context, index) =>
                  _buildUserRow(users[index], roleType),
            ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.outlineLight.withOpacity(0.5)),
        ),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: _buildHeaderText('NAME')),
          Expanded(flex: 3, child: _buildHeaderText('EMAIL')),
          Expanded(flex: 2, child: _buildHeaderText('PHONE')),
          Expanded(child: _buildHeaderText('ACTIONS')),
        ],
      ),
    );
  }

  Widget _buildHeaderText(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: AppTheme.textSecondary.withOpacity(0.7),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildUserRow(UserModel user, String roleType) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                  child: Text(
                    user.firstName[0],
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBlue,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${user.firstName} ${user.lastName}',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              user.email,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppTheme.textMain,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              user.phone ?? '-',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: AppTheme.primaryBlue,
                  ),
                  onPressed: () => _showAddUserDialog(roleType, user: user),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: Color(0xFFEF4444),
                  ),
                  onPressed: () => _showDeleteConfirmation(user, roleType),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
