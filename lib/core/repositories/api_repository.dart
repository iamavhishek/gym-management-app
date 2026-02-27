import 'dart:async';
import 'dart:convert';

import 'package:gym_management_app/core/config/constants.dart';
import 'package:gym_management_app/core/utils/logger.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiRepository {
  final String baseUrl;
  final _logoutController = StreamController<void>.broadcast();

  ApiRepository({required this.baseUrl});

  Stream<void> get logoutStream => _logoutController.stream;

  Future<Map<String, String>> _getHeaders({bool isProtected = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.authTokenKey);
    final gymId = prefs.getString(AppConstants.selectedGymIdKey);
    return {
      'Content-Type': 'application/json',
      if (token != null && isProtected) 'Authorization': 'Bearer $token',
      'X-Gym-Id': ?gymId,
    };
  }

  Future<dynamic> _request(
    Future<http.Response> Function() requestBuilder, {
    required String endpoint,
    bool isProtected = true,
  }) async {
    try {
      var response = await requestBuilder();

      if (isProtected && response.statusCode == 401) {
        final success = await _refreshToken();
        if (success) {
          response = await requestBuilder();
        }
      }

      return _handleResponse(response, endpoint);
    } catch (e, stack) {
      if (e is Exception && e.toString().contains('401')) {
        // Handle specifically if needed, but _refreshToken should have handled it
      }
      GymLogger.error('Request failed: $endpoint', error: e, stackTrace: stack);
      rethrow;
    }
  }

  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? params,
    bool isProtected = true,
  }) async {
    return _request(
      () async {
        final uri = Uri.parse('$baseUrl$endpoint').replace(
          queryParameters: params,
        );
        final headers = await _getHeaders(isProtected: isProtected);
        return await http.get(uri, headers: headers);
      },
      endpoint: endpoint,
      isProtected: isProtected,
    );
  }

  Future<dynamic> post(
    String endpoint, {
    dynamic body,
    bool isProtected = true,
  }) async {
    return _request(
      () async {
        final uri = Uri.parse('$baseUrl$endpoint');
        final headers = await _getHeaders(isProtected: isProtected);
        return await http.post(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
      },
      endpoint: endpoint,
      isProtected: isProtected,
    );
  }

  Future<dynamic> put(
    String endpoint, {
    dynamic body,
    bool isProtected = true,
  }) async {
    return _request(
      () async {
        final uri = Uri.parse('$baseUrl$endpoint');
        final headers = await _getHeaders(isProtected: isProtected);
        return await http.put(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
      },
      endpoint: endpoint,
      isProtected: isProtected,
    );
  }

  Future<dynamic> delete(String endpoint, {bool isProtected = true}) async {
    return _request(
      () async {
        final uri = Uri.parse('$baseUrl$endpoint');
        final headers = await _getHeaders(isProtected: isProtected);
        return await http.delete(uri, headers: headers);
      },
      endpoint: endpoint,
      isProtected: isProtected,
    );
  }

  Future<bool> _refreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString(AppConstants.refreshTokenKey);
      if (refreshToken == null) return false;

      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh-tokens'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse =
            jsonDecode(response.body) as Map<String, dynamic>;
        final Map<String, dynamic>? data =
            jsonResponse['data'] as Map<String, dynamic>?;
        final Map<String, dynamic>? tokens =
            data?['tokens'] as Map<String, dynamic>?;

        String? findToken(String camelKey, String snakeKey) {
          return tokens?[camelKey] as String? ??
              tokens?[snakeKey] as String? ??
              data?[camelKey] as String? ??
              data?[snakeKey] as String? ??
              jsonResponse[camelKey] as String? ??
              jsonResponse[snakeKey] as String?;
        }

        final String? token =
            findToken('accessToken', 'access_token') ??
            jsonResponse['token'] as String?;

        final String? newRefreshToken = findToken(
          'refreshToken',
          'refresh_token',
        );

        if (token != null) {
          await prefs.setString(AppConstants.authTokenKey, token);
          if (newRefreshToken != null) {
            await prefs.setString(
              AppConstants.refreshTokenKey,
              newRefreshToken,
            );
          }
          return true;
        }
      }

      // If refresh fails or returns 401, clear tokens and notify for logout
      await prefs.clear();
      _logoutController.add(null);
      return false;
    } catch (e) {
      GymLogger.error('Token refresh failed', error: e);
      return false;
    }
  }

  void dispose() {
    _logoutController.close();
  }

  dynamic _handleResponse(http.Response response, String endpoint) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body);
    } else {
      if (response.statusCode == 502) {
        GymLogger.error('Bad Gateway (502) at $endpoint');
        throw Exception(
          'Service unavailable. The server is likely being updated or is temporarily down.',
        );
      }
      Map<String, dynamic> body;
      try {
        body = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        GymLogger.error(
          'Server error: ${response.statusCode}',
          error: response.body,
        );
        throw Exception(
          'Server error: ${response.statusCode}. Please try again later.',
        );
      }
      final message =
          body['message'] ??
          'Unknown error occurred (Status: ${response.statusCode})';
      GymLogger.error('API Error (${response.statusCode}): $message');
      throw Exception(message);
    }
  }
}
