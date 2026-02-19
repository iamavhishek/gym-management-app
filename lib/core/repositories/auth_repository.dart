import 'dart:convert';

import 'package:gym_management_app/core/config/constants.dart';
import 'package:gym_management_app/core/models/user_model.dart';
import 'package:gym_management_app/core/repositories/api_repository.dart';
import 'package:gym_management_app/core/utils/logger.dart';
import 'package:gym_management_app/core/models/user_role.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository {
  final ApiRepository _apiRepository;

  AuthRepository(this._apiRepository);

  Future<void> requestOtp(String email) async {
    await _apiRepository.post(
      '/auth/request-otp',
      body: {'identifier': email},
    );
  }

  Future<UserModel> verifyOtp(String email, String otp) async {
    final response = await _apiRepository.post(
      '/auth/login',
      body: {'identifier': email, 'otp': otp},
    );

    GymLogger.info(
      'AuthRepository: verifyOtp response data keys: ${response['data']?.keys}',
    );

    final data = response['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Invalid response from server: missing data object');
    }

    // API returns tokens object with accessToken and refreshToken
    final tokens = data['tokens'] as Map<String, dynamic>?;
    final token = tokens?['accessToken'];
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
    await prefs.setString(
      AppConstants.userRoleKey,
      userJson['role']?.toString() ?? '',
    );
    await prefs.setString(AppConstants.userIdKey, userJson['id'].toString());
    await prefs.setString('user_data', jsonEncode(userJson));

    return UserModel.fromJson(userJson);
  }

  Future<void> register(
    String email,
    String password,
    String firstName,
    String lastName,
    String role,
  ) async {
    await _apiRepository.post(
      '/auth/register',
      body: {
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
        'role': role,
      },
    );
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
