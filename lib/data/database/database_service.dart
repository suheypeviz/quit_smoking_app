import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:postgres/postgres.dart';
import '../../core/constants/asset_paths.dart';

class DatabaseService {
  Connection? _connection;

  Future<void>? _linking;

  Future<void> connect() async {
    if (_connection != null) return;
    _linking ??= _connectImpl();
    await _linking;
  }

  Future<void> _connectImpl() async {
    // Android emulator cannot use 'localhost' to reach the host machine.
    // It must use '10.0.2.2'. iOS and Desktop can use 'localhost'.
    final String hostname = Platform.isAndroid ? '10.0.2.2' : 'localhost';

    try {
      _connection = await Connection.open(
        Endpoint(
          host: hostname,
          port: 5432,
          database: 'myappdb',
          username: 'admin',
          password: 'password123',
        ),
        settings: ConnectionSettings(
          sslMode: SslMode.disable, // Local connections usually don't use SSL
        ),
      );
      print('Connected to PostgreSQL database!');
      await createTable();
      await createContentTables();
      try {
        await seedContent();
      } catch (e) {
        print('Error seeding content: $e');
        // Don't kill connection if seeding fails, but maybe simple tables exist?
      }
    } catch (e) {
      print('Error connecting to database: $e');
      print('Make sure PostgreSQL is running on $hostname:5432');
      _connection = null; // Ensure we can retry
      rethrow; // Re-throw so callers know connection failed
    } finally {
      _linking = null;
    }
  }

  Future<void> _ensureConnection() async {
    if (_connection != null && _connection!.isOpen) {
      return; // Already connected
    }

    // Force close existing if not null but closed/broken to clear state
    if (_connection != null) {
      try {
        await _connection!.close();
      } catch (_) {}
      _connection = null;
    }

    // Try to connect with the timeout
    try {
      await connect().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw TimeoutException(
            'Database connection timeout',
            const Duration(seconds: 5),
          );
        },
      );
    } on TimeoutException catch (e) {
      print('Failed to ensure database connection (timeout): $e');
      _connection = null;
      rethrow;
    } catch (e) {
      print('Failed to ensure database connection: $e');
      _connection = null;
      rethrow;
    }
  }

  Future<void> createTable() async {
    if (_connection == null) return;

    try {
      await _connection!.execute("""
        CREATE TABLE IF NOT EXISTS users (
          user_id SERIAL PRIMARY KEY,
          user_name VARCHAR(100) NOT NULL,
          password_hash VARCHAR(255),
          quit_date TIMESTAMP,
          cigarettes_per_day INTEGER DEFAULT 0,
          financial_tracking_json TEXT,
          refresh_token_hash VARCHAR(255),
          token_revoked_at TIMESTAMP,
          profile_picture_url VARCHAR(500)
        );
      """);

      // Add columns if they don't exist (for existing databases)
      try {
        await _connection!.execute("""
          ALTER TABLE users 
          ADD COLUMN IF NOT EXISTS refresh_token_hash VARCHAR(255);
        """);
      } catch (e) {
        // Column might already exist, ignore
      }

      try {
        await _connection!.execute("""
          ALTER TABLE users 
          ADD COLUMN IF NOT EXISTS token_revoked_at TIMESTAMP;
        """);
      } catch (e) {
        // Column might already exist, ignore
      }

      try {
        await _connection!.execute("""
          ALTER TABLE users 
          ADD COLUMN IF NOT EXISTS profile_picture_url VARCHAR(500);
        """);
      } catch (e) {
        // Column might already exist, ignore
      }

      try {
        await _connection!.execute("""
          ALTER TABLE users 
          ADD COLUMN IF NOT EXISTS profile_picture_url VARCHAR(500);
        """);
      } catch (e) {
        // Column might already exist, ignore
      }

      try {
        await _connection!.execute("""
          ALTER TABLE users 
          ADD COLUMN IF NOT EXISTS cigarettes_per_day INTEGER DEFAULT 0;
        """);
      } catch (e) {
        // Column might already exist, ignore
      }

      try {
        await _connection!.execute("""
          ALTER TABLE users 
          ADD COLUMN IF NOT EXISTS financial_tracking_json TEXT;
        """);
      } catch (e) {
        // Column might already exist, ignore
      }

      try {
        // Attempt to convert quit_date to TIMESTAMP if it's DATE
        // Note: This might fail if cast is complex, but for DATE to TIMESTAMP it should work.
        // We use a safe ALTER that only runs if needed (hard to detect type easily in raw SQL without catalog queries).
        // For simplicity, we'll try to ALTER types.
        await _connection!.execute("""
          ALTER TABLE users 
          ALTER COLUMN quit_date TYPE TIMESTAMP USING quit_date::TIMESTAMP;
        """);
      } catch (e) {
        // Might fail if already timestamp or incompatible, ignore for now
      }

      print('Users table ready');
    } catch (e) {
      print('Error creating users table: $e');
    }
  }

  Future<void> createContentTables() async {
    if (_connection == null) return;

    try {
      await _connection!.execute("""
        CREATE TABLE IF NOT EXISTS categories (
            category_id VARCHAR(50) PRIMARY KEY,
            label VARCHAR(100) NOT NULL,
            icon_name VARCHAR(50)
        );
      """);

      await _connection!.execute("""
        CREATE TABLE IF NOT EXISTS health_insights (
            insight_id VARCHAR(50) PRIMARY KEY,
            title VARCHAR(255) NOT NULL,
            subtitle TEXT,
            hero_image_key VARCHAR(100),
            category_ids TEXT[], 
            science TEXT[],
            timeline JSONB,
            evidence_links JSONB
        );
      """);

      await _connection!.execute("""
        CREATE TABLE IF NOT EXISTS quotes (
            quote_id VARCHAR(50) PRIMARY KEY,
            text TEXT NOT NULL,
            author VARCHAR(100),
            tags TEXT[]
        );
      """);

      // Add constraints if they don't exist (using DO block for safety/idempotency in raw SQL is hard,
      // so we just try/catch the constraint creation separately or check system catalog?
      // Postgres simpler approach: just try to add, if fails (exists) ignore.)
      // However, basic CREATE TABLE doesn't support IF NOT EXISTS for constraints easily.
      // We will skip complex constraint checks to avoid startup errors on existing tables.

      print('Content tables ready');
    } catch (e) {
      print('Error creating content tables: $e');
    }
  }

  Future<void> seedContent() async {
    if (_connection == null) return;

    try {
      // Check if categories exist
      final catCheck = await _connection!.execute(
        'SELECT 1 FROM categories LIMIT 1',
      );
      if (catCheck.isEmpty) {
        print('Seeding categories and insights...');
        final jsonString = await rootBundle.loadString(AssetPaths.insights);
        final data = jsonDecode(jsonString) as Map<String, dynamic>;

        // Seed Categories
        final categories = (data['categories'] as List)
            .cast<Map<String, dynamic>>();
        for (final cat in categories) {
          await _connection!.execute(
            Sql.named(
              'INSERT INTO categories (category_id, label, icon_name) VALUES (@id, @label, @icon)',
            ),
            parameters: {
              'id': cat['id'],
              'label': cat['label'],
              'icon': cat['icon'],
            },
          );
        }

        // Seed Insights
        final insights = (data['insights'] as List)
            .cast<Map<String, dynamic>>();
        for (final insight in insights) {
          await _connection!.execute(
            Sql.named('''
               INSERT INTO health_insights 
               (insight_id, title, subtitle, hero_image_key, category_ids, science, timeline, evidence_links) 
               VALUES (@id, @title, @subtitle, @hero, @cats, @science, @timeline, @links)
             '''),
            parameters: {
              'id': insight['id'],
              'title': insight['title'],
              'subtitle': insight['subtitle'],
              'hero': insight['heroImageKey'],
              'cats': (insight['categoryIds'] as List?)?.cast<String>() ?? [],
              'science': (insight['science'] as List?)?.cast<String>() ?? [],
              'timeline': jsonEncode(insight['timeline']),
              'links': jsonEncode(insight['evidenceLinks']),
            },
          );
        }
      }

      // Check if quotes exist
      final quoteCheck = await _connection!.execute(
        'SELECT 1 FROM quotes LIMIT 1',
      );
      if (quoteCheck.isEmpty) {
        print('Seeding quotes...');
        final jsonString = await rootBundle.loadString(AssetPaths.quotes);
        final data = jsonDecode(jsonString) as Map<String, dynamic>;
        final quotes = (data['quotes'] as List).cast<Map<String, dynamic>>();

        for (final q in quotes) {
          await _connection!.execute(
            Sql.named(
              'INSERT INTO quotes (quote_id, text, author, tags) VALUES (@id, @text, @author, @tags)',
            ),
            parameters: {
              'id': q['id'],
              'text': q['text'],
              'author': q['author'],
              'tags': (q['tags'] as List?)?.cast<String>() ?? [],
            },
          );
        }
      }
    } catch (e) {
      print('Error seeding content: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getInsightCategories() async {
    try {
      await _ensureConnection();
      if (_connection == null || !_connection!.isOpen) return [];
      final result = await _connection!.execute(
        'SELECT category_id, label, icon_name FROM categories',
      );
      return result
          .map((r) => {'id': r[0], 'label': r[1], 'icon': r[2]})
          .toList();
    } on TimeoutException {
      print('Timeout getting insight categories');
      return [];
    } catch (e) {
      print('Error getting insight categories: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getHealthInsights() async {
    try {
      await _ensureConnection();
      if (_connection == null || !_connection!.isOpen) return [];

      // Note: arrays and jsonb come back as specific types depending on driver
      final result = await _connection!.execute(
        'SELECT insight_id, title, subtitle, hero_image_key, category_ids, science, timeline, evidence_links FROM health_insights',
      );

      return result.map((r) {
        return {
          'id': r[0],
          'title': r[1],
          'subtitle': r[2],
          'heroImageKey': r[3],
          'categoryIds': r[4], // List<dynamic> or List<String>
          'science': r[5],
          'timeline': r[6], // Should be valid JSON object/list usually
          'evidenceLinks': r[7],
        };
      }).toList();
    } on TimeoutException {
      print('Timeout getting health insights');
      return [];
    } catch (e) {
      print('Error getting health insights: $e');
      // Return empty list instead of throwing to prevent UI from hanging
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getQuotes() async {
    await _ensureConnection();
    if (_connection == null) return [];
    final result = await _connection!.execute(
      'SELECT quote_id, text, author, tags FROM quotes',
    );
    return result
        .map((r) => {'id': r[0], 'text': r[1], 'author': r[2], 'tags': r[3]})
        .toList();
  }

  int? _currentUserId;

  Future<void> saveUser({
    required String name,
    required DateTime? quitDate,
    required int cigarettesPerDay,
    required String financialTrackingJson,
    String? passwordHash,
    String? profilePictureUrl,
  }) async {
    await _ensureConnection();
    if (_connection == null) return;
    if (_currentUserId == null) {
      print('Error saving user: No user logged in');
      return;
    }

    try {
      // Update current user
      await _connection!.execute(
        Sql.named(
          'UPDATE users SET user_name = @name, quit_date = @quitDate, cigarettes_per_day = @cigs, financial_tracking_json = @financial, profile_picture_url = @profilePic WHERE user_id = @id',
        ),
        parameters: {
          'id': _currentUserId,
          'name': name,
          'quitDate': quitDate,
          'cigs': cigarettesPerDay,
          'financial': financialTrackingJson,
          'profilePic': profilePictureUrl,
        },
      );
    } catch (e) {
      print('Error saving user: $e');
      rethrow;
    }
  }

  Future<void> registerUser({
    required String name,
    required String passwordHash,
    DateTime? quitDate,
    int cigarettesPerDay = 0,
    String financialTrackingJson = '{}',
  }) async {
    await _ensureConnection();
    if (_connection == null) return;

    try {
      final result = await _connection!.execute(
        Sql.named(
          'INSERT INTO users (user_name, password_hash, quit_date, cigarettes_per_day, financial_tracking_json) VALUES (@name, @pass, @quitDate, @cigs, @financial) RETURNING user_id',
        ),
        parameters: {
          'name': name,
          'pass': passwordHash,
          'quitDate': quitDate,
          'cigs': cigarettesPerDay,
          'financial': financialTrackingJson,
        },
      );
      if (result.isNotEmpty) {
        _currentUserId = result.first[0] as int;
      }
    } catch (e) {
      print('Error registering user: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getUser() async {
    await _ensureConnection();
    if (_connection == null) return null;
    if (_currentUserId == null) return null;

    try {
      final result = await _connection!.execute(
        Sql.named(
          'SELECT user_name, quit_date, cigarettes_per_day, financial_tracking_json, profile_picture_url FROM users WHERE user_id = @id LIMIT 1',
        ),
        parameters: {'id': _currentUserId},
      );

      if (result.isEmpty) return null;

      final row = result.first;
      return {
        'userName': row[0] as String,
        'quitDate': row[1] as DateTime?,
        'cigarettesPerDay': row[2] as int,
        'financialTrackingJson': row[3] as String?,
        'profilePictureUrl': row[4] as String?,
      };
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> login(
    String username,
    String passwordHash,
  ) async {
    await _ensureConnection();
    if (_connection == null) return null;

    try {
      final result = await _connection!.execute(
        Sql.named(
          'SELECT user_id, user_name, quit_date, cigarettes_per_day, financial_tracking_json, profile_picture_url FROM users WHERE user_name = @name AND password_hash = @hash LIMIT 1',
        ),
        parameters: {'name': username, 'hash': passwordHash},
      );

      if (result.isEmpty) return null;

      final row = result.first;
      _currentUserId = row[0] as int; // Set session

      return {
        'userName': row[1] as String,
        'quitDate': row[2] as DateTime?,
        'cigarettesPerDay': row[3] as int,
        'financialTrackingJson': row[4] as String?,
        'profilePictureUrl': row[5] as String?,
      };
    } catch (e) {
      print('Error logging in: $e');
      return null;
    }
  }

  Future<bool> checkUserExists(String username) async {
    await _ensureConnection();
    if (_connection == null) return false;

    try {
      final result = await _connection!.execute(
        Sql.named('SELECT 1 FROM users WHERE user_name = @name LIMIT 1'),
        parameters: {'name': username},
      );
      return result.isNotEmpty;
    } catch (e) {
      print('Error checking user existence: $e');
      return false;
    }
  }

  Future<void> close() async {
    await _connection?.close();
    _connection = null;
    _currentUserId = null;
  }

  void clearCurrentUser() {
    _currentUserId = null;
  }

  /// Gets the current user ID
  int? getCurrentUserId() {
    return _currentUserId;
  }

  /// Sets the current user ID (used when restoring from token)
  void setCurrentUserId(int userId) {
    _currentUserId = userId;
  }

  /// Stores refresh token hash for a user
  Future<void> storeRefreshTokenHash(
    int userId,
    String refreshTokenHash,
  ) async {
    await _ensureConnection();
    if (_connection == null) return;

    try {
      await _connection!.execute(
        Sql.named(
          'UPDATE users SET refresh_token_hash = @hash, token_revoked_at = NULL WHERE user_id = @id',
        ),
        parameters: {'id': userId, 'hash': refreshTokenHash},
      );
    } catch (e) {
      print('Error storing refresh token hash: $e');
      rethrow;
    }
  }

  /// Gets refresh token hash for a user
  Future<String?> getRefreshTokenHash(int userId) async {
    await _ensureConnection();
    if (_connection == null) return null;

    try {
      final result = await _connection!.execute(
        Sql.named(
          'SELECT refresh_token_hash FROM users WHERE user_id = @id LIMIT 1',
        ),
        parameters: {'id': userId},
      );

      if (result.isEmpty) return null;
      return result.first[0] as String?;
    } catch (e) {
      print('Error getting refresh token hash: $e');
      return null;
    }
  }

  /// Checks if tokens are revoked for a user
  Future<bool> isTokenRevoked(int userId) async {
    await _ensureConnection();
    if (_connection == null) return true; // Assume revoked if can't check

    try {
      final result = await _connection!.execute(
        Sql.named(
          'SELECT token_revoked_at FROM users WHERE user_id = @id LIMIT 1',
        ),
        parameters: {'id': userId},
      );

      if (result.isEmpty) return true; // User doesn't exist, consider revoked

      final revokedAt = result.first[0] as DateTime?;
      return revokedAt != null;
    } catch (e) {
      print('Error checking token revocation: $e');
      return true; // Assume revoked on error
    }
  }

  /// Revokes all tokens for a user
  Future<void> revokeTokens(int userId) async {
    await _ensureConnection();
    if (_connection == null) return;

    try {
      await _connection!.execute(
        Sql.named(
          'UPDATE users SET token_revoked_at = @now, refresh_token_hash = NULL WHERE user_id = @id',
        ),
        parameters: {'id': userId, 'now': DateTime.now()},
      );
    } catch (e) {
      print('Error revoking tokens: $e');
      rethrow;
    }
  }

  /// Validates refresh token hash against stored hash
  Future<bool> validateRefreshToken(int userId, String refreshToken) async {
    await _ensureConnection();
    if (_connection == null) return false;

    // First check if tokens are revoked
    final isRevoked = await isTokenRevoked(userId);
    if (isRevoked) {
      return false;
    }

    // Get stored hash
    final storedHash = await getRefreshTokenHash(userId);
    if (storedHash == null) {
      return false;
    }

    // Hash the provided token and compare
    final tokenHash = _hashToken(refreshToken);
    return tokenHash == storedHash;
  }

  /// Hashes a token (using same method as password hashing)
  String _hashToken(String token) {
    final bytes = utf8.encode(token);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
