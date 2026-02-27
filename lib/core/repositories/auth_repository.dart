import 'dart:convert';

import 'package:gym_management_app/core/config/constants.dart';
import 'package:gym_management_app/core/models/user_model.dart';
import 'package:gym_management_app/core/models/user_role.dart';
import 'package:gym_management_app/core/repositories/api_repository.dart';
import 'package:gym_management_app/core/utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository {
  final ApiRepository _apiRepository;

  AuthRepository(this._apiRepository);

  Stream<void> get logoutStream => _apiRepository.logoutStream;

  Future<void> requestOtp(String email) async {
    await _apiRepository.post(
      '/auth/request-otp',
      body: {'identifier': email},
      isProtected: false,
    );
  }

  Future<UserModel> verifyOtp(String email, String otp) async {
    final response = await _apiRepository.post(
      '/auth/login',
      body: {'identifier': email, 'otp': otp},
      isProtected: false,
    );

    GymLogger.info(
      'AuthRepository: verifyOtp response data keys: ${response['data']?.keys}',
    );

    final data = response['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Invalid response from server: missing data object');
    }

    final tokens = data['tokens'] as Map<String, dynamic>?;
    final token = tokens?['accessToken'];
    final refreshToken = tokens?['refreshToken'];
    final userJson = data['user'] as Map<String, dynamic>?;

    if (token == null || userJson == null) {
      throw Exception(
        'Invalid response from server: missing token or user data',
      );
    }

    // Map roleId to role string using UserRole enum
    final roleId = userJson['roleId'];
    userJson['role'] = UserRole.fromId(roleId).name;
    GymLogger.info(
      'AuthRepository: Mapped roleId $roleId to role ${userJson['role']}',
    );

    // Ensure ID is a string (API returns int)
    userJson['id'] = userJson['id'].toString();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.authTokenKey, token.toString());
    if (refreshToken != null) {
      await prefs.setString(
        AppConstants.refreshTokenKey,
        refreshToken.toString(),
      );
    }
    await prefs.setString(
      AppConstants.userRoleKey,
      userJson['role']?.toString() ?? '',
    );
    await prefs.setString(AppConstants.userIdKey, userJson['id'].toString());
    await prefs.setString('user_data', jsonEncode(userJson));

    return UserModel.fromJson(userJson);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(AppConstants.authTokenKey);
  }

  Future<UserModel?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    if (userData != null) {
      try {
        return UserModel.fromJson(jsonDecode(userData) as Map<String, dynamic>);
      } catch (e) {
        return null;
      }
    }
    return null;
  }
}
