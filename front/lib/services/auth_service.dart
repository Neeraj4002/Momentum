import 'package:trajectory/core/constants/api_constants.dart';
import 'package:trajectory/models/user.dart';
import 'package:trajectory/services/api_client.dart';
import 'package:trajectory/services/storage_service.dart';

/// Auth Response containing tokens
class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final String tokenType;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'],
      refreshToken: json['refresh_token'],
      tokenType: json['token_type'],
    );
  }
}

/// Auth Service for authentication operations
class AuthService {
  final ApiClient _apiClient;
  final StorageService _storage;

  AuthService({
    required ApiClient apiClient,
    required StorageService storage,
  }) : _apiClient = apiClient,
       _storage = storage;

  /// Register a new user (returns auth tokens, then use getCurrentUser to get user data)
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.register,
      body: {
        'email': email,
        'password': password,
        'full_name': fullName,
      },
      requireAuth: false,
    );
    
    final authResponse = AuthResponse.fromJson(response);
    
    // Save tokens immediately after registration
    await _storage.saveAccessToken(authResponse.accessToken);
    await _storage.saveRefreshToken(authResponse.refreshToken);
    
    return authResponse;
  }

  /// Login with email and password
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.postForm(
      ApiConstants.login,
      body: {
        'username': email,
        'password': password,
      },
    );
    
    final authResponse = AuthResponse.fromJson(response);
    
    // Save tokens
    await _storage.saveAccessToken(authResponse.accessToken);
    await _storage.saveRefreshToken(authResponse.refreshToken);
    
    return authResponse;
  }

  /// Get current user
  Future<User> getCurrentUser() async {
    final response = await _apiClient.get(ApiConstants.me);
    return User.fromJson(response);
  }

  /// Update user profile
  Future<User> updateProfile({
    String? fullName,
    int? timeHorizon,
    int? dailyCommitmentMinutes,
  }) async {
    final body = <String, dynamic>{};
    if (fullName != null) body['full_name'] = fullName;
    if (timeHorizon != null) body['time_horizon'] = timeHorizon;
    if (dailyCommitmentMinutes != null) {
      body['daily_commitment_minutes'] = dailyCommitmentMinutes;
    }
    
    final response = await _apiClient.put(ApiConstants.me, body: body);
    return User.fromJson(response);
  }

  /// Refresh access token
  Future<AuthResponse> refreshToken() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null) {
      throw Exception('No refresh token available');
    }
    
    final response = await _apiClient.post(
      ApiConstants.refreshToken,
      body: {'refresh_token': refreshToken},
      requireAuth: false,
    );
    
    final authResponse = AuthResponse.fromJson(response);
    
    // Save new tokens
    await _storage.saveAccessToken(authResponse.accessToken);
    await _storage.saveRefreshToken(authResponse.refreshToken);
    
    return authResponse;
  }

  /// Logout
  Future<void> logout() async {
    await _storage.clearTokens();
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await _storage.getAccessToken();
    return token != null;
  }
}
