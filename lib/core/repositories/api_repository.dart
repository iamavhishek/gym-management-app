import 'dart:convert';

import 'package:gym_management_app/core/config/constants.dart';
import 'package:gym_management_app/core/utils/logger.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiRepository {
  final String baseUrl;

  ApiRepository({required this.baseUrl});

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.authTokenKey);
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String endpoint, {Map<String, String>? params}) async {
    final uri = Uri.parse('$baseUrl$endpoint').replace(queryParameters: params);
    final headers = await _getHeaders();

    try {
      final response = await http.get(uri, headers: headers);
      return _handleResponse(response, endpoint);
    } catch (e, stack) {
      GymLogger.error('GET Request failed: $uri', error: e, stackTrace: stack);
      throw Exception('Network error: $e');
    }
  }

  Future<dynamic> post(String endpoint, {dynamic body}) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();

    try {
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
      return _handleResponse(response, endpoint);
    } catch (e, stack) {
      GymLogger.error('POST Request failed: $uri', error: e, stackTrace: stack);
      throw Exception('Network error: $e');
    }
  }

  Future<dynamic> put(String endpoint, {dynamic body}) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();

    try {
      final response = await http.put(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
      return _handleResponse(response, endpoint);
    } catch (e, stack) {
      GymLogger.error('PUT Request failed: $uri', error: e, stackTrace: stack);
      throw Exception('Network error: $e');
    }
  }

  Future<dynamic> delete(String endpoint) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();

    try {
      final response = await http.delete(uri, headers: headers);
      return _handleResponse(response, endpoint);
    } catch (e, stack) {
      GymLogger.error(
        'DELETE Request failed: $uri',
        error: e,
        stackTrace: stack,
      );
      throw Exception('Network error: $e');
    }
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
