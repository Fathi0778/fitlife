import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/constants/api_config.dart';
import '../core/utils/app_exception.dart';
import '../core/utils/firebase_error_mapper.dart';

/// Sends requests to the FitLife API backend service.
///
/// Every request carries the logged-in user's Firebase ID token
/// (Authorization: Bearer <token>). The server verifies it and only returns
/// that user's own data. Network and server problems are turned into
/// friendly AppException messages.
class ApiService {
  ApiService({FirebaseAuth? auth, String? baseUrl})
      : _auth = auth ?? FirebaseAuth.instance,
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final FirebaseAuth _auth;
  final String _baseUrl;

  /// GET request that returns the decoded JSON object.
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
  }) async {
    final token = await _idToken();
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final client = HttpClient()..connectionTimeout = ApiConfig.timeout;

    try {
      final request = await client.getUrl(uri).timeout(ApiConfig.timeout);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      final response = await request.close().timeout(ApiConfig.timeout);
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(ApiConfig.timeout);
      final json = body.isEmpty ? const <String, dynamic>{} : jsonDecode(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (json is Map<String, dynamic>) return json;
        throw const FormatException('Expected a JSON object');
      }
      throw AppException(_errorMessage(response.statusCode, json));
    } on AppException {
      rethrow;
    } on SocketException {
      throw const AppException(
        'Cannot reach the FitLife server. Check your internet connection '
        'and try again.',
      );
    } on TimeoutException {
      throw const AppException(
        'The FitLife server took too long to respond. Please try again.',
      );
    } on HandshakeException {
      throw const AppException(
        'A secure connection to the FitLife server could not be made.',
      );
    } on FormatException {
      throw const AppException(
        'The FitLife server sent an unexpected response.',
      );
    } on HttpException {
      throw const AppException(
        'Cannot reach the FitLife server. Please try again.',
      );
    } finally {
      client.close();
    }
  }

  /// The current user's Firebase ID token (refreshed by Firebase when needed).
  Future<String> _idToken() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException('Please log in again to view this report.');
    }
    try {
      final token = await user.getIdToken();
      if (token == null || token.isEmpty) {
        throw const AppException('Please log in again to view this report.');
      }
      return token;
    } on FirebaseAuthException catch (e) {
      throw AppException(FirebaseErrorMapper.auth(e));
    }
  }

  /// Uses the server's own message where it is meant for users.
  static String _errorMessage(int status, Object? json) {
    final error = json is Map<String, dynamic> ? json['error'] : null;
    final serverMessage = error is Map<String, dynamic> && error['message'] is String
        ? error['message'] as String
        : null;

    if (status == 401) {
      return 'Your session has expired. Please log out and log in again.';
    }
    if (status == 400 && serverMessage != null) return serverMessage;
    if (status == 404) return 'The requested report could not be found.';
    if (status >= 500) {
      return 'The FitLife server had a problem. Please try again later.';
    }
    return serverMessage ?? 'Something went wrong. Please try again.';
  }
}
