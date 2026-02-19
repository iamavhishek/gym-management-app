import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_management_app/core/blocs/auth/auth_bloc.dart';
import 'package:gym_management_app/core/blocs/auth/auth_event.dart';
import 'package:gym_management_app/core/blocs/auth/auth_state.dart';
import 'package:gym_management_app/core/config/flavor.dart';
import 'package:gym_management_app/core/config/routes.dart';
import 'package:gym_management_app/core/models/workout_model.dart';
import 'package:gym_management_app/core/utils/logger.dart';
import 'package:gym_management_app/core/models/user_role.dart';
import 'package:gym_management_app/ui/config/theme.dart';
import 'package:gym_management_app/ui/screens/admin/add_member_screen.dart';
import 'package:gym_management_app/ui/screens/admin/add_trainer_screen.dart';
import 'package:gym_management_app/ui/screens/admin/dashboard_screen.dart';
import 'package:gym_management_app/ui/screens/admin/edit_membership_screen.dart';
import 'package:gym_management_app/ui/screens/admin/member_detail_screen.dart';
import 'package:gym_management_app/ui/screens/admin/payments_screen.dart';
import 'package:gym_management_app/ui/screens/admin/plans_screen.dart';
import 'package:gym_management_app/ui/screens/admin/record_payment_screen.dart';
import 'package:gym_management_app/ui/screens/admin/reports_screen.dart';
import 'package:gym_management_app/ui/screens/admin/trainer_detail_screen.dart';
import 'package:gym_management_app/ui/screens/admin/trainers_screen.dart';
// Screens
import 'package:gym_management_app/ui/screens/auth/login_screen.dart';
import 'package:gym_management_app/ui/screens/auth/otp_screen.dart';
import 'package:gym_management_app/ui/screens/auth/register_screen.dart';
import 'package:gym_management_app/ui/screens/common/members_screen.dart';
import 'package:gym_management_app/ui/screens/common/notifications_screen.dart';
import 'package:gym_management_app/ui/screens/common/qr_scanner_screen.dart';
import 'package:gym_management_app/ui/screens/common/splash_screen.dart';
import 'package:gym_management_app/ui/screens/common/workout_plan_screen.dart';
import 'package:gym_management_app/ui/screens/member/attendance_screen.dart';
import 'package:gym_management_app/ui/screens/member/member_dashboard.dart';
import 'package:gym_management_app/ui/screens/member/profile_screen.dart';
import 'package:gym_management_app/ui/screens/trainer/create_workout_screen.dart';
import 'package:gym_management_app/ui/screens/trainer/trainer_dashboard.dart';
import 'package:gym_management_app/ui/widgets/scaffold_with_navbar.dart';

class AppRouter {
  static GoRouter createRouter(
    AuthBloc authBloc, {
    AppFlavor flavor = AppFlavor.member,
    String initialLocation = AppRoutes.splash,
  }) {
    return GoRouter(
      initialLocation: initialLocation,
      refreshListenable: _AuthRefreshListenable(authBloc),
      redirect: (context, state) {
        final authState = authBloc.state;
        final path = state.matchedLocation;
        GymLogger.info(
          'Router Redirect Check: path="$path", state=${authState.runtimeType}, flavor=${flavor.name}',
        );

        final bool isAuthRoute =
            path == AppRoutes.login ||
            path == AppRoutes.register ||
            path == AppRoutes.otp;

        final bool isSplash = path == AppRoutes.splash || path == '/';

        if (authState is AuthAuthenticated) {
          final user = authState.user;
          final userRole = UserRole.fromName(user.role);
          final role = userRole.name;

          final isAdmin =
              userRole == UserRole.admin ||
              userRole == UserRole.manager ||
              userRole == UserRole.receptionist;
          final isTrainer = userRole == UserRole.trainer;
          final isMember = userRole == UserRole.member;

          GymLogger.info(
            'User Authed INFO: role="$role", enum=${userRole.name}, isAdmin=$isAdmin, isTrainer=$isTrainer, isMember=$isMember',
          );

          // 1. Flavor Enforcement
          if (flavor != AppFlavor.all) {
            bool isAllowed = false;
            if (flavor == AppFlavor.admin && isAdmin) isAllowed = true;
            if (flavor == AppFlavor.trainer && isTrainer) isAllowed = true;
            if (flavor == AppFlavor.member && isMember) isAllowed = true;

            if (!isAllowed) {
              GymLogger.warning(
                'FLAVOR MISMATCH: App is ${flavor.name} but user is $role. Logging out.',
              );
              authBloc.add(const AuthEvent.logout());
              return AppRoutes.login;
            }
          }

          // 2. Already Authenticated: Redirect to dashboard if on login/splash/otp/register
          if (isAuthRoute || isSplash) {
            final target = isAdmin
                ? AppRoutes.adminDashboard
                : (isTrainer
                      ? AppRoutes.trainerDashboard
                      : AppRoutes.memberDashboard);
            GymLogger.info(
              'REDIRECTING authed user from $path to dashboard: $target',
            );
            return target;
          }

          // 3. Route Access Logic (RBAC)
          // Admin only routes
          if (path.startsWith('/admin') && !isAdmin) {
            final target = isTrainer
                ? AppRoutes.trainerDashboard
                : AppRoutes.memberDashboard;
            GymLogger.warning(
              'RBAC DENIED: Admin path $path with role $role. Redirecting to $target',
            );
            return target;
          }

          // Trainer only routes
          if (path.startsWith('/trainer') && !isTrainer && !isAdmin) {
            final target = isAdmin
                ? AppRoutes.adminDashboard
                : AppRoutes.memberDashboard;
            GymLogger.warning(
              'RBAC DENIED: Trainer path $path with role $role. Redirecting to $target',
            );
            return target;
          }

          // Member only routes
          if (path.startsWith('/member') && !isMember && !isAdmin) {
            final target = isAdmin
                ? AppRoutes.adminDashboard
                : AppRoutes.trainerDashboard;
            GymLogger.warning(
              'RBAC DENIED: Member path $path with role $role. Redirecting to $target',
            );
            return target;
          }

          GymLogger.info('ACCESS GRANTED to $path');
          return null; // Allow access
        } else if (authState is AuthUnauthenticated) {
          // If unauthenticated and on any route that isn't an auth route, go to login
          if (!isAuthRoute) {
            GymLogger.info('UNAUTHED ACCESS: Redirecting from $path to login.');
            return AppRoutes.login;
          }
          return null;
        } else {
          // Initial or Loading states: stay on current screen (usually Splash)
          GymLogger.info(
            'No redirect action for state ${authState.runtimeType}',
          );
          return null;
        }
      },
      routes: [
        // Auth & Splash
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.otp,
          builder: (context, state) {
            final email = state.extra as String? ?? '';
            return OtpScreen(email: email);
          },
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) => const RegisterScreen(),
        ),

        // Admin Shell
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return ScaffoldWithNavBar(
              navigationShell: navigationShell,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_rounded),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_alt_rounded),
                  label: 'Members',
                ),
                NavigationDestination(
                  icon: Icon(Icons.fitness_center_rounded),
                  label: 'Trainers',
                ),
                NavigationDestination(
                  icon: Icon(Icons.account_balance_wallet_rounded),
                  label: 'Payments',
                ),
                NavigationDestination(
                  icon: Icon(Icons.analytics_rounded),
                  label: 'Analytics',
                ),
              ],
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.adminDashboard,
                  builder: (context, state) => const AdminDashboard(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.adminMembers,
                  builder: (context, state) => const MembersScreen(),
                  routes: [
                    GoRoute(
                      path: 'add',
                      builder: (context, state) => const AddMemberScreen(),
                    ),
                    GoRoute(
                      path: ':id',
                      builder: (context, state) => MemberDetailScreen(
                        memberId: state.pathParameters['id']!,
                      ),
                      routes: [
                        GoRoute(
                          path: 'edit',
                          builder: (context, state) => AddMemberScreen(
                            memberId: state.pathParameters['id'],
                          ),
                        ),
                        GoRoute(
                          path: 'membership-edit',
                          builder: (context, state) => EditMembershipScreen(
                            memberId: state.pathParameters['id']!,
                          ),
                        ),
                        GoRoute(
                          path: 'workouts',
                          builder: (context, state) => WorkoutPlanScreen(
                            memberId: state.pathParameters['id'],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.adminTrainers,
                  builder: (context, state) => const TrainersScreen(),
                  routes: [
                    GoRoute(
                      path: 'add',
                      builder: (context, state) => const AddTrainerScreen(),
                    ),
                    GoRoute(
                      path: ':id',
                      builder: (context, state) => TrainerDetailScreen(
                        trainerId: state.pathParameters['id']!,
                      ),
                      routes: [
                        GoRoute(
                          path: 'edit',
                          builder: (context, state) => AddTrainerScreen(
                            trainerId: state.pathParameters['id'],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.adminPayments,
                  builder: (context, state) {
                    final args = state.extra as Map<String, dynamic>?;
                    return PaymentsScreen(
                      memberId: args?['memberId'] as String?,
                    );
                  },
                  routes: [
                    GoRoute(
                      path: 'record',
                      builder: (context, state) {
                        final args = state.extra as Map<String, dynamic>?;
                        return RecordPaymentScreen(
                          initialMemberId: args?['memberId'] as String?,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.adminReports,
                  builder: (context, state) => const ReportsScreen(),
                ),
              ],
            ),
          ],
        ),

        // Member Shell
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return ScaffoldWithNavBar(
              navigationShell: navigationShell,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(
                    Icons.home_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.fitness_center_outlined),
                  selectedIcon: Icon(
                    Icons.fitness_center_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                  label: 'Workouts',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_today_outlined),
                  selectedIcon: Icon(
                    Icons.calendar_today_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                  label: 'Attendance',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(
                    Icons.person_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                  label: 'Profile',
                ),
              ],
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.memberDashboard,
                  builder: (context, state) => const MemberDashboard(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.memberWorkouts,
                  builder: (context, state) => const WorkoutPlanScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.memberAttendance,
                  builder: (context, state) => const AttendanceScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.memberProfile,
                  builder: (context, state) => const ProfileScreen(),
                ),
              ],
            ),
          ],
        ),

        // Trainer Shell
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return ScaffoldWithNavBar(
              navigationShell: navigationShell,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(
                    Icons.dashboard_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_alt_outlined),
                  selectedIcon: Icon(
                    Icons.people_alt_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                  label: 'Clients',
                ),
                NavigationDestination(
                  icon: Icon(Icons.fitness_center_outlined),
                  selectedIcon: Icon(
                    Icons.fitness_center_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                  label: 'Workouts',
                ),
                NavigationDestination(
                  icon: Icon(Icons.notifications_outlined),
                  selectedIcon: Icon(
                    Icons.notifications_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                  label: 'Alerts',
                ),
              ],
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.trainerDashboard,
                  builder: (context, state) => const TrainerDashboard(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.trainerClients,
                  builder: (context, state) => const MembersScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.trainerWorkouts,
                  builder: (context, state) =>
                      const WorkoutPlanScreen(isTemplateMode: true),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.notifications,
                  builder: (context, state) => const NotificationsScreen(),
                ),
              ],
            ),
          ],
        ),

        // Independent routes
        GoRoute(
          path: AppRoutes.adminPlans,
          builder: (context, state) => const PlansScreen(),
        ),
        GoRoute(
          path: AppRoutes.trainerWorkoutsAdd,
          builder: (context, state) {
            final args = state.extra as Map<String, dynamic>?;
            return CreateWorkoutScreen(
              isTemplate: (args?['isTemplate'] as bool?) ?? false,
              plan: args?['plan'] as WorkoutPlanModel?,
            );
          },
          routes: [
            GoRoute(
              path: ':memberId',
              builder: (context, state) => CreateWorkoutScreen(
                memberId: state.pathParameters['memberId']!,
              ),
            ),
          ],
        ),

        // Common
        GoRoute(
          path: AppRoutes.qrScanner,
          builder: (context, state) => const QrScannerScreen(),
        ),
      ],
    );
  }
}

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(AuthBloc authBloc) {
    _subscription = authBloc.stream.listen((state) {
      GymLogger.info(
        'AuthRefreshListenable: Auth state changed to ${state.runtimeType}, notifying router',
      );
      notifyListeners();
    });
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
