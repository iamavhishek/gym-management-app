import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gym_management_app/core/utils/logger.dart';
import 'package:gym_management_app/core/blocs/auth/auth_event.dart';
import 'package:gym_management_app/core/blocs/auth/auth_state.dart';
import 'package:gym_management_app/core/repositories/auth_repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authService;

  AuthBloc(this._authService) : super(const AuthState.initial()) {
    on<AuthEvent>((event, emit) async {
      GymLogger.info('AuthBloc Event: ${event.runtimeType}');
      await event.when(
        started: () async {
          emit(const AuthState.loading());
          try {
            final user = await _authService.getStoredUser();
            if (user != null) {
              GymLogger.info(
                'Stored user found: ${user.email}, role: ${user.role}',
              );
              emit(AuthState.authenticated(user));
            } else {
              GymLogger.info('No stored user found');
              emit(const AuthState.unauthenticated());
            }
          } catch (e) {
            GymLogger.error('Auth started failed', error: e);
            emit(
              const AuthState.unauthenticated('Failed to check auth status'),
            );
          }
        },
        requestOtp: (email) async {
          emit(const AuthState.loading());
          try {
            await _authService.requestOtp(email);
            emit(const AuthState.success('OTP sent to your email!'));
          } catch (e) {
            GymLogger.error('OTP request failed', error: e);
            emit(AuthState.unauthenticated(e.toString()));
          }
        },
        verifyOtp: (email, otp) async {
          emit(const AuthState.loading());
          try {
            final user = await _authService.verifyOtp(email, otp);
            GymLogger.info('OTP verified: ${user.email}, role: ${user.role}');
            emit(AuthState.authenticated(user));
          } catch (e) {
            GymLogger.error('OTP verification failed', error: e);
            emit(AuthState.unauthenticated(e.toString()));
          }
        },
        register: (email, password, firstName, lastName) async {
          emit(const AuthState.loading());
          try {
            await _authService.register(
              email,
              password,
              firstName,
              lastName,
              'member',
            );
            emit(const AuthState.success('Account created! Please login.'));
          } catch (e) {
            GymLogger.error('Registration failed', error: e);
            emit(AuthState.unauthenticated(e.toString()));
          }
        },
        logout: () async {
          GymLogger.info('Logging out');
          await _authService.logout();
          emit(const AuthState.unauthenticated());
        },
      );
    });
  }

  @override
  void onChange(Change<AuthState> change) {
    super.onChange(change);
    GymLogger.info(
      'AuthBloc State Change: ${change.currentState.runtimeType} -> ${change.nextState.runtimeType}',
    );
  }
}
