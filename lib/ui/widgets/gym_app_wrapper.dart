import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gym_management_app/core/blocs/auth/auth_bloc.dart';
import 'package:gym_management_app/core/blocs/auth/auth_event.dart';
import 'package:gym_management_app/core/blocs/gym/gym_bloc.dart';
import 'package:gym_management_app/core/blocs/gym/gym_event.dart';
import 'package:gym_management_app/core/blocs/member/member_bloc.dart';
import 'package:gym_management_app/core/blocs/notification/notification_bloc.dart';
import 'package:gym_management_app/core/blocs/payment/payment_bloc.dart';
import 'package:gym_management_app/core/blocs/plans/plans_bloc.dart';
import 'package:gym_management_app/core/blocs/stats/stats_bloc.dart';
import 'package:gym_management_app/core/blocs/trainer/trainer_bloc.dart';
import 'package:gym_management_app/core/blocs/user_management/customer/customer_bloc.dart';
import 'package:gym_management_app/core/blocs/user_management/manager/manager_bloc.dart';
import 'package:gym_management_app/core/blocs/user_management/trainer/trainer_management_bloc.dart';
import 'package:gym_management_app/core/config/environment.dart';
import 'package:gym_management_app/core/repositories/api_repository.dart';
import 'package:gym_management_app/core/repositories/auth_repository.dart';
import 'package:gym_management_app/core/repositories/gym_repository.dart';
import 'package:gym_management_app/core/repositories/member_repository.dart';
import 'package:gym_management_app/core/repositories/notification_repository.dart';
import 'package:gym_management_app/core/repositories/payment_repository.dart';
import 'package:gym_management_app/core/repositories/report_repository.dart';
import 'package:gym_management_app/core/repositories/storage_repository.dart';
import 'package:gym_management_app/core/repositories/trainer_repository.dart';
import 'package:gym_management_app/core/repositories/user_management_repository.dart';

class GymAppWrapper extends StatelessWidget {
  final Widget child;
  final AppEnvironment environment;

  const GymAppWrapper({
    super.key,
    required this.child,
    this.environment = AppEnvironment.dev,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<StorageRepository>(
          create: (context) => StorageRepository(),
        ),
        RepositoryProvider<ApiRepository>(
          create: (context) => ApiRepository(baseUrl: environment.baseUrl),
          dispose: (repository) => repository.dispose(),
        ),
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepository(context.read<ApiRepository>()),
        ),
        RepositoryProvider<PaymentRepository>(
          create: (context) => PaymentRepository(context.read<ApiRepository>()),
        ),
        RepositoryProvider<MemberRepository>(
          create: (context) => MemberRepository(context.read<ApiRepository>()),
        ),
        RepositoryProvider<TrainerRepository>(
          create: (context) => TrainerRepository(context.read<ApiRepository>()),
        ),
        RepositoryProvider<NotificationRepository>(
          create: (context) =>
              NotificationRepository(context.read<ApiRepository>()),
        ),
        RepositoryProvider<ReportRepository>(
          create: (context) => ReportRepository(context.read<ApiRepository>()),
        ),
        RepositoryProvider<UserManagementRepository>(
          create: (context) =>
              UserManagementRepository(context.read<ApiRepository>()),
        ),
        RepositoryProvider<GymRepository>(
          create: (context) => GymRepository(
            context.read<ApiRepository>(),
            context.read<StorageRepository>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) =>
                AuthBloc(context.read<AuthRepository>())
                  ..add(const AuthEvent.started()),
          ),
          BlocProvider<PlansBloc>(
            create: (context) => PlansBloc(context.read<PaymentRepository>()),
          ),
          BlocProvider<MemberBloc>(
            create: (context) => MemberBloc(context.read<MemberRepository>()),
          ),
          BlocProvider<TrainerBloc>(
            create: (context) => TrainerBloc(context.read<TrainerRepository>()),
          ),
          BlocProvider<PaymentBloc>(
            create: (context) => PaymentBloc(context.read<PaymentRepository>()),
          ),
          BlocProvider<NotificationBloc>(
            create: (context) =>
                NotificationBloc(context.read<NotificationRepository>()),
          ),
          BlocProvider<StatsBloc>(
            create: (context) => StatsBloc(
              context.read<ReportRepository>(),
              context.read<PaymentRepository>(),
            ),
          ),
          BlocProvider<GymBloc>(
            create: (context) =>
                GymBloc(context.read<GymRepository>())
                  ..add(const GymEvent.started()),
          ),
          BlocProvider<CustomerBloc>(
            create: (context) => CustomerBloc(
              context.read<UserManagementRepository>(),
              context.read<StorageRepository>(),
            ),
          ),
          BlocProvider<TrainerManagementBloc>(
            create: (context) => TrainerManagementBloc(
              context.read<UserManagementRepository>(),
              context.read<StorageRepository>(),
            ),
          ),
          BlocProvider<ManagerBloc>(
            create: (context) => ManagerBloc(
              context.read<UserManagementRepository>(),
              context.read<StorageRepository>(),
            ),
          ),
        ],
        child: child,
      ),
    );
  }
}
