import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

/// JWT Service for token generation and validation
///
/// This service handles JWT token creation and validation.
/// For production, tokens should be generated on the backend server.
/// This implementation is for client-side token handling.
class JwtService {
  // In production, this should be a secure secret stored on the backend
  // For client-side, we use a simple secret (backend should handle actual signing)
  static const String _secretKey = 'your-secret-key-change-in-production';

  // Token expiration times
  static const Duration accessTokenExpiry = Duration(hours: 1);
  static const Duration refreshTokenExpiry = Duration(days: 7);

  /// Generates a JWT access token
  ///
  /// In a real application, this should be done on the backend.
  /// This is a simplified client-side implementation for demonstration.
  static String generateAccessToken({
    required int userId,
    required String username,
  }) {
    final now = DateTime.now();
    final expiry = now.add(accessTokenExpiry);

    final payload = {
      'userId': userId,
      'username': username,
      'iat': now.millisecondsSinceEpoch ~/ 1000, // Issued at
      'exp': expiry.millisecondsSinceEpoch ~/ 1000, // Expiration
      'type': 'access',
    };

    return _encodeJWT(payload);
  }

  /// Generates a JWT refresh token
  static String generateRefreshToken({
    required int userId,
    required String username,
  }) {
    final now = DateTime.now();
    final expiry = now.add(refreshTokenExpiry);

    final payload = {
      'userId': userId,
      'username': username,
      'iat': now.millisecondsSinceEpoch ~/ 1000,
      'exp': expiry.millisecondsSinceEpoch ~/ 1000,
      'type': 'refresh',
    };

    return _encodeJWT(payload);
  }

  /// Validates a JWT token
  static bool isValidToken(String token) {
    try {
      if (JwtDecoder.isExpired(token)) {
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Decodes JWT token and returns payload
  static Map<String, dynamic>? decodeToken(String token) {
    try {
      if (!isValidToken(token)) {
        return null;
      }
      return JwtDecoder.decode(token);
    } catch (e) {
      return null;
    }
  }

  /// Gets user ID from token
  static int? getUserIdFromToken(String token) {
    final payload = decodeToken(token);
    if (payload == null) return null;
    return payload['userId'] as int?;
  }

  /// Gets username from token
  static String? getUsernameFromToken(String token) {
    final payload = decodeToken(token);
    if (payload == null) return null;
    return payload['username'] as String?;
  }

  /// Checks if token is expired
  static bool isExpired(String token) {
    try {
      return JwtDecoder.isExpired(token);
    } catch (e) {
      return true;
    }
  }

  /// Gets token expiration date
  static DateTime? getExpirationDate(String token) {
    try {
      return JwtDecoder.getExpirationDate(token);
    } catch (e) {
      return null;
    }
  }

  /// Simple JWT encoding (for client-side demo)
  ///
  /// WARNING: In production, JWT signing should be done on the backend
  /// with proper cryptographic signing (HS256, RS256, etc.)
  /// This is a simplified base64 encoding for demonstration purposes.
  static String _encodeJWT(Map<String, dynamic> payload) {
    // Header
    final header = {'alg': 'HS256', 'typ': 'JWT'};

    // Encode header and payload
    final headerEncoded = base64Url
        .encode(utf8.encode(jsonEncode(header)))
        .replaceAll('=', '');
    final payloadEncoded = base64Url
        .encode(utf8.encode(jsonEncode(payload)))
        .replaceAll('=', '');

    // Create signature (simplified - in production use proper HMAC)
    final signature = _createSignature('$headerEncoded.$payloadEncoded');

    return '$headerEncoded.$payloadEncoded.$signature';
  }

  /// Creates a simple signature (for demo purposes)
  /// In production, use proper HMAC-SHA256 signing
  static String _createSignature(String data) {
    final key = utf8.encode(_secretKey);
    final bytes = utf8.encode(data);
    final hmac = Hmac(sha256, key);
    final digest = hmac.convert(bytes);
    return base64Url.encode(digest.bytes).replaceAll('=', '');
  }
}
