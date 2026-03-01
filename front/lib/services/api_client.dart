import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:trajectory/core/constants/api_constants.dart';
import 'package:trajectory/services/storage_service.dart';

/// API Exception
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? data;

  ApiException(this.message, {this.statusCode, this.data});

  @override
  String toString() => message;
}

/// HTTP API Client for Trajectory backend
class ApiClient {
  final http.Client _client;
  final StorageService _storage;
  
  ApiClient({
    http.Client? client,
    required StorageService storage,
  }) : _client = client ?? http.Client(),
       _storage = storage;

  /// Get auth headers
  Future<Map<String, String>> _getHeaders({bool requireAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (requireAuth) {
      final token = await _storage.getAccessToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    
    return headers;
  }

  /// Parse response
  dynamic _parseResponse(http.Response response) {
    final body = response.body.isNotEmpty 
        ? jsonDecode(response.body) 
        : null;
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    
    // Handle error responses
    String message = 'An error occurred';
    if (body is Map<String, dynamic>) {
      message = body['detail'] ?? body['message'] ?? message;
    }
    
    throw ApiException(
      message,
      statusCode: response.statusCode,
      data: body is Map<String, dynamic> ? body : null,
    );
  }

  /// GET request
  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? queryParams,
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint')
        .replace(queryParameters: queryParams);
    
    final response = await _client.get(
      uri,
      headers: await _getHeaders(requireAuth: requireAuth),
    ).timeout(ApiConstants.connectionTimeout);
    
    return _parseResponse(response);
  }

  /// POST request
  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    
    final response = await _client.post(
      uri,
      headers: await _getHeaders(requireAuth: requireAuth),
      body: body != null ? jsonEncode(body) : null,
    ).timeout(ApiConstants.connectionTimeout);
    
    return _parseResponse(response);
  }

  /// POST form data (for login)
  Future<dynamic> postForm(
    String endpoint, {
    required Map<String, String> body,
    bool requireAuth = false,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    
    final headers = await _getHeaders(requireAuth: requireAuth);
    headers['Content-Type'] = 'application/x-www-form-urlencoded';
    
    final response = await _client.post(
      uri,
      headers: headers,
      body: body,
    ).timeout(ApiConstants.connectionTimeout);
    
    return _parseResponse(response);
  }

  /// PUT request
  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    
    final response = await _client.put(
      uri,
      headers: await _getHeaders(requireAuth: requireAuth),
      body: body != null ? jsonEncode(body) : null,
    ).timeout(ApiConstants.connectionTimeout);
    
    return _parseResponse(response);
  }

  /// DELETE request
  Future<dynamic> delete(
    String endpoint, {
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    
    final response = await _client.delete(
      uri,
      headers: await _getHeaders(requireAuth: requireAuth),
    ).timeout(ApiConstants.connectionTimeout);
    
    return _parseResponse(response);
  }

  /// Dispose client
  void dispose() {
    _client.close();
  }
}
