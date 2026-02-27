import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_management_app/core/blocs/auth/auth_bloc.dart';
import 'package:gym_management_app/core/blocs/auth/auth_state.dart';
import 'package:gym_management_app/core/blocs/gym/gym_bloc.dart';
import 'package:gym_management_app/core/blocs/gym/gym_state.dart';
import 'package:gym_management_app/core/config/routes.dart';
import 'package:gym_management_app/core/utils/logger.dart';
import 'package:gym_management_app/ui/screens/admin/add_member_screen.dart';
import 'package:gym_management_app/ui/screens/admin/add_trainer_screen.dart';
import 'package:gym_management_app/ui/screens/admin/dashboard_screen.dart';
import 'package:gym_management_app/ui/screens/admin/edit_membership_screen.dart';
import 'package:gym_management_app/ui/screens/admin/member_detail_screen.dart';
import 'package:gym_management_app/ui/screens/admin/members_screen.dart';
import 'package:gym_management_app/ui/screens/admin/payments_screen.dart';
import 'package:gym_management_app/ui/screens/admin/plans_screen.dart';
import 'package:gym_management_app/ui/screens/admin/record_payment_screen.dart';
import 'package:gym_management_app/ui/screens/admin/reports_screen.dart';
import 'package:gym_management_app/ui/screens/admin/settings_screen.dart';
import 'package:gym_management_app/ui/screens/admin/trainer_detail_screen.dart';
import 'package:gym_management_app/ui/screens/admin/trainers_screen.dart';
import 'package:gym_management_app/ui/screens/admin/users_management_screen.dart';
import 'package:gym_management_app/ui/screens/auth/login_screen.dart';
import 'package:gym_management_app/ui/screens/auth/otp_screen.dart';
import 'package:gym_management_app/ui/screens/common/gym_selection_screen.dart';
import 'package:gym_management_app/ui/screens/common/splash_screen.dart';
import 'package:gym_management_app/ui/widgets/scaffold_with_navbar.dart';

class AppRouter {
  static GoRouter createRouter(
    AuthBloc authBloc,
    GymBloc gymBloc, {
    String initialLocation = AppRoutes.adminDashboard,
  }) {
    return GoRouter(
      initialLocation: initialLocation,
      refreshListenable: _AppRefreshListenable(authBloc, gymBloc),
      redirect: (context, state) {
        final authState = authBloc.state;
        final gymState = gymBloc.state;
        final path = state.matchedLocation;

        final bool isAuthRoute =
            path == AppRoutes.login || path == AppRoutes.otp;

        final bool isSplash = path == AppRoutes.splash;

        return authState.maybeWhen(
          authenticated: (user) {
            // If authenticated and on login/otp/splash, go to dashboard
            if (isAuthRoute || isSplash) {
              return AppRoutes.adminDashboard;
            }

            // Check if gym selection is needed
            if (gymState is GymNeedsSelection) {
              if (path != AppRoutes.gymSelection) {
                return AppRoutes.gymSelection;
              }
              return null;
            }

            // If a gym is selected and we are still on the selection screen, go to dashboard
            if (path == AppRoutes.gymSelection && gymState is GymLoaded) {
              return AppRoutes.adminDashboard;
            }

            return null;
          },
          unauthenticated: (_) {
            // If unauthenticated and not on an auth route or splash, go to login
            if (!isAuthRoute && !isSplash) {
              return AppRoutes.login;
            }
            return null;
          },
          orElse: () => null,
        );
      },
      routes: [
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
          path: AppRoutes.gymSelection,
          builder: (context, state) => const GymSelectionScreen(),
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
                NavigationDestination(
                  icon: Icon(Icons.card_membership_rounded),
                  label: 'Plans',
                ),
                NavigationDestination(
                  icon: Icon(Icons.manage_accounts_rounded),
                  label: 'Users',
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
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.adminPlans,
                  builder: (context, state) => const PlansScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.adminUsers,
                  builder: (context, state) => const UsersManagementScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.settings,
                  builder: (context, state) => const SettingsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _AppRefreshListenable extends ChangeNotifier {
  _AppRefreshListenable(AuthBloc authBloc, GymBloc gymBloc) {
    _authSubscription = authBloc.stream.listen((state) {
      GymLogger.info(
        'AppRefreshListenable: Auth state changed to ${state.runtimeType}, notifying router',
      );
      notifyListeners();
    });
    _gymSubscription = gymBloc.stream.listen((state) {
      GymLogger.info(
        'AppRefreshListenable: Gym state changed to ${state.runtimeType}, notifying router',
      );
      notifyListeners();
    });
  }

  late final StreamSubscription<AuthState> _authSubscription;
  late final StreamSubscription<GymState> _gymSubscription;

  @override
  void dispose() {
    _authSubscription.cancel();
    _gymSubscription.cancel();
    super.dispose();
  }
}
