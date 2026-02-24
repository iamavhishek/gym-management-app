import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_management_app/core/blocs/auth/auth_bloc.dart';
import 'package:gym_management_app/core/blocs/auth/auth_event.dart';
import 'package:gym_management_app/core/blocs/auth/auth_state.dart';
import 'package:gym_management_app/core/config/routes.dart';
import 'package:gym_management_app/core/utils/logger.dart';
import 'package:gym_management_app/core/models/user_role.dart';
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
import 'package:gym_management_app/ui/screens/admin/trainer_detail_screen.dart';
import 'package:gym_management_app/ui/screens/admin/trainers_screen.dart';
import 'package:gym_management_app/ui/screens/auth/login_screen.dart';
import 'package:gym_management_app/ui/screens/auth/otp_screen.dart';
import 'package:gym_management_app/ui/screens/common/splash_screen.dart';
import 'package:gym_management_app/ui/widgets/scaffold_with_navbar.dart';

class AppRouter {
  static GoRouter createRouter(
    AuthBloc authBloc, {
    String initialLocation = AppRoutes.adminDashboard,
  }) {
    return GoRouter(
      initialLocation: initialLocation,
      refreshListenable: _AuthRefreshListenable(authBloc),
      redirect: (context, state) {
        // final authState = authBloc.state;
        // final path = state.matchedLocation;
        // GymLogger.info(
        //   'Router Redirect Check: path="$path", state=${authState.runtimeType}',
        // );

        // final bool isAuthRoute =
        //     path == AppRoutes.login || path == AppRoutes.otp;

        // final bool isSplash = path == AppRoutes.splash || path == '/';

        // if (authState is AuthAuthenticated) {
        //   final user = authState.user;
        //   final userRole = UserRole.fromName(user.role);
        //   final role = userRole.name;

        //   final isAuthorized =
        //       userRole == UserRole.admin || userRole == UserRole.manager;

        //   GymLogger.info(
        //     'User Authed INFO: role="$role", enum=${userRole.name}, isAuthorized=$isAuthorized',
        //   );

        //   if (!isAuthorized) {
        //     GymLogger.warning(
        //       'UNAUTHORIZED ROLE: $role attempting to access Admin App. Logging out.',
        //     );
        //     authBloc.add(const AuthEvent.logout());
        //     return AppRoutes.login;
        //   }

        //   if (isAuthRoute || isSplash) {
        //     GymLogger.info(
        //       'REDIRECTING authed user from $path to dashboard: ${AppRoutes.adminDashboard}',
        //     );
        //     return AppRoutes.adminDashboard;
        //   }

        //   if (!path.startsWith('/admin') && !isAuthRoute && !isSplash) {
        //     GymLogger.warning(
        //       'RBAC DENIED: Path $path is not an admin path. Redirecting to ${AppRoutes.adminDashboard}',
        //     );
        //     return AppRoutes.adminDashboard;
        //   }

        //   GymLogger.info('ACCESS GRANTED to $path');
        //   return null;
        // } else if (authState is AuthUnauthenticated) {
        //   if (!isAuthRoute) {
        //     GymLogger.info('UNAUTHED ACCESS: Redirecting from $path to login.');
        //     return AppRoutes.adminDashboard;
        //   }
        // }
        return null;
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
          ],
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
