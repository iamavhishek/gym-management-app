import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_event.freezed.dart';

@freezed
abstract class AuthEvent with _$AuthEvent {
  const factory AuthEvent.started() = _Started;
  const factory AuthEvent.requestOtp({
    required String email,
  }) = _RequestOtp;
  const factory AuthEvent.verifyOtp({
    required String email,
    required String otp,
  }) = _VerifyOtp;
  const factory AuthEvent.logout() = _Logout;
}
