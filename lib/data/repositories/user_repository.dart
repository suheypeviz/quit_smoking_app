import 'dart:convert';
import '../database/database_service.dart';
import '../../domain/models/financial_tracking.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/models/auth_tokens.dart';
import '../../core/utils/hash_util.dart';
import '../../core/services/jwt_service.dart';
import '../../core/services/token_storage_service.dart';

class UserRepository {
  final DatabaseService _db;
  UserRepository(this._db);

  Future<UserProfile> loadProfile() async {
    // First, try to restore user from token if not already set
    final userId = await TokenStorageService.getUserId();
    if (userId != null && _db.getCurrentUserId() == null) {
      _db.setCurrentUserId(userId);
    }

    final data = await _db.getUser();
    if (data == null) {
      throw Exception('No user logged in. Please log in to continue.');
    }

    final financialJson = data['financialTrackingJson'] as String?;
    FinancialTracking financial;
    if (financialJson != null && financialJson.isNotEmpty && financialJson != '{}') {
      financial = FinancialTracking.fromJson(jsonDecode(financialJson));
    } else {
      financial = FinancialTracking(
        frequency: SpendFrequency.daily,
        amount: 0,
        currencyCode: "USD",
      );
    }

    final userName = data['userName'] as String?;
    if (userName == null || userName.isEmpty) {
      throw Exception('User data is invalid. Please log in again.');
    }

    return UserProfile(
      quitDateTime: data['quitDate'] as DateTime?,
      cigarettesPerDay: data['cigarettesPerDay'] as int? ?? 0,
      financialTracking: financial,
      name: userName,
      profilePictureUrl: data['profilePictureUrl'] as String?,
    );
  }

  Future<void> saveQuitDate(DateTime? dt) async {
    final current = await loadProfile();
    await _saveProfile(current.copyWith(quitDateTime: dt));
  }

  Future<void> saveCigsPerDay(int v) async {
    final current = await loadProfile();
    await _saveProfile(current.copyWith(cigarettesPerDay: v));
  }

  Future<void> saveFinancial(FinancialTracking v) async {
    final current = await loadProfile();
    await _saveProfile(current.copyWith(financialTracking: v));
  }

  Future<void> saveUserName(String name) async {
    final current = await loadProfile();
    await _saveProfile(current.copyWith(name: name));
  }

  Future<AuthTokens?> login(String username, String password) async {
    final hash = hashPassword(password);
    final userData = await _db.login(username, hash);
    
    if (userData == null) {
      return null;
    }

    // Get user ID from database
    final userId = _db.getCurrentUserId();
    if (userId == null) {
      return null;
    }

    // Generate JWT tokens
    final accessToken = JwtService.generateAccessToken(
      userId: userId,
      username: username,
    );
    final refreshToken = JwtService.generateRefreshToken(
      userId: userId,
      username: username,
    );

    final tokens = AuthTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      userId: userId,
      username: username,
    );

    // Store tokens securely on device
    await TokenStorageService.saveAccessToken(accessToken);
    await TokenStorageService.saveRefreshToken(refreshToken);
    await TokenStorageService.saveUserId(userId);

    // Store refresh token hash in database for validation and revocation
    final refreshTokenHash = hashPassword(refreshToken);
    await _db.storeRefreshTokenHash(userId, refreshTokenHash);

    return tokens;
  }

  Future<AuthTokens?> register(String username, String password) async {
    if (await _db.checkUserExists(username)) {
      return null;
    }
    
    final hash = hashPassword(password);
    await _db.registerUser(
      name: username,
      passwordHash: hash,
      quitDate: null,
    );

    // Get the newly created user ID
    final userId = _db.getCurrentUserId();
    if (userId == null) {
      return null;
    }

    // Generate JWT tokens
    final accessToken = JwtService.generateAccessToken(
      userId: userId,
      username: username,
    );
    final refreshToken = JwtService.generateRefreshToken(
      userId: userId,
      username: username,
    );

    final tokens = AuthTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      userId: userId,
      username: username,
    );

    // Store tokens securely on device
    await TokenStorageService.saveAccessToken(accessToken);
    await TokenStorageService.saveRefreshToken(refreshToken);
    await TokenStorageService.saveUserId(userId);

    // Store refresh token hash in database for validation and revocation
    final refreshTokenHash = hashPassword(refreshToken);
    await _db.storeRefreshTokenHash(userId, refreshTokenHash);

    return tokens;
  }

  /// Refreshes access token using refresh token with rotation
  /// Implements refresh token rotation for enhanced security
  Future<AuthTokens?> refreshAccessToken() async {
    final refreshToken = await TokenStorageService.getRefreshToken();
    if (refreshToken == null) {
      return null;
    }

    // Validate refresh token structure
    if (!JwtService.isValidToken(refreshToken)) {
      await TokenStorageService.clearAllTokens();
      return null;
    }

    final userId = JwtService.getUserIdFromToken(refreshToken);
    final username = JwtService.getUsernameFromToken(refreshToken);

    if (userId == null || username == null) {
      await TokenStorageService.clearAllTokens();
      return null;
    }

    // Validate refresh token against database (check revocation and hash)
    final isValid = await _db.validateRefreshToken(userId, refreshToken);
    if (!isValid) {
      // Token is revoked or doesn't match stored hash
      await TokenStorageService.clearAllTokens();
      return null;
    }

    // Generate new access token
    final newAccessToken = JwtService.generateAccessToken(
      userId: userId,
      username: username,
    );

    // Generate new refresh token (rotation)
    final newRefreshToken = JwtService.generateRefreshToken(
      userId: userId,
      username: username,
    );

    // Store new tokens securely on device
    await TokenStorageService.saveAccessToken(newAccessToken);
    await TokenStorageService.saveRefreshToken(newRefreshToken);

    // Store new refresh token hash in database
    final newRefreshTokenHash = hashPassword(newRefreshToken);
    await _db.storeRefreshTokenHash(userId, newRefreshTokenHash);

    return AuthTokens(
      accessToken: newAccessToken,
      refreshToken: newRefreshToken,
      userId: userId,
      username: username,
    );
  }

  /// Validates stored tokens and refreshes if needed
  Future<bool> validateAndRefreshTokens() async {
    final accessToken = await TokenStorageService.getAccessToken();
    final refreshToken = await TokenStorageService.getRefreshToken();
    
    if (accessToken == null || refreshToken == null) {
      return false;
    }

    // Extract user ID from refresh token to check revocation
    final userId = JwtService.getUserIdFromToken(refreshToken);
    if (userId == null) {
      return false;
    }

    // Check if tokens are revoked in database
    final isRevoked = await _db.isTokenRevoked(userId);
    if (isRevoked) {
      await TokenStorageService.clearAllTokens();
      return false;
    }

    // If access token is still valid, return true
    if (JwtService.isValidToken(accessToken)) {
      return true;
    }

    // Access token expired, try to refresh
    final refreshed = await refreshAccessToken();
    return refreshed != null;
  }

  /// Logout - clears all tokens and revokes them in database
  Future<void> logout() async {
    // Get user ID before clearing tokens
    final userId = await TokenStorageService.getUserId();
    
    // Revoke tokens in database
    if (userId != null) {
      await _db.revokeTokens(userId);
    }
    
    // Clear tokens from device storage
    await TokenStorageService.clearAllTokens();
    _db.clearCurrentUser();
  }

  /// Revokes tokens for the current user (useful for security scenarios)
  Future<void> revokeAllTokens() async {
    final userId = await TokenStorageService.getUserId();
    if (userId != null) {
      await _db.revokeTokens(userId);
      await TokenStorageService.clearAllTokens();
      _db.clearCurrentUser();
    }
  }

  Future<void> _saveProfile(UserProfile profile) async {
    await _db.saveUser(
      name: profile.name,
      quitDate: profile.quitDateTime,
      cigarettesPerDay: profile.cigarettesPerDay,
      financialTrackingJson: jsonEncode(profile.financialTracking.toJson()),
      profilePictureUrl: profile.profilePictureUrl,
    );
  }

  Future<void> saveProfilePictureUrl(String? url) async {
    final current = await loadProfile();
    await _saveProfile(current.copyWith(profilePictureUrl: url));
  }
}
