import 'dart:io';
import 'package:postgres/postgres.dart';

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
          database: 'postgres', // Default DB name
          username: 'postgres', // Default user
          password: 'mysecretpassword', // The password you set in Docker
        ),
        settings: ConnectionSettings(
          sslMode: SslMode.disable, // Local connections usually don't use SSL
        ),
      );
      print('Connected to PostgreSQL database!');
      await createTable();
    } catch (e) {
      print('Error connecting to database: $e');
      _connection = null; // Ensure we can retry
    } finally {
      _linking = null;
    }
  }

  Future<void> _ensureConnection() async {
    if (_connection == null) {
      await connect();
    }
  }

  Future<void> createTable() async {
    // Called from connect, so _connection should be valid or passing through here safely?
    // If called externally, we might need check.
    if (_connection == null) return; 

    try {
      await _connection!.execute("""
        CREATE TABLE IF NOT EXISTS users (
          user_id SERIAL PRIMARY KEY,
          user_name VARCHAR(100) NOT NULL,
          quit_date TIMESTAMP,
          cigarettes_per_day INTEGER DEFAULT 0,
          financial_tracking_json TEXT
        );
      """);
      print('Table created successfully');
    } catch (e) {
      print('Error creating table: $e');
    }
  }

  Future<void> saveUser({
    required String name,
    required DateTime? quitDate,
    required int cigarettesPerDay,
    required String financialTrackingJson,
  }) async {
    await _ensureConnection();
    if (_connection == null) return;

    try {
      // Check if user exists (assuming single user app, we basically upsert row 1)
      final checkResult = await _connection!.execute('SELECT user_id FROM users LIMIT 1');
      
      if (checkResult.isEmpty) {
        // Insert
        await _connection!.execute(
          Sql.named('INSERT INTO users (user_name, quit_date, cigarettes_per_day, financial_tracking_json) VALUES (@name, @quitDate, @cigs, @financial)'),
          parameters: {
            'name': name,
            'quitDate': quitDate,
            'cigs': cigarettesPerDay,
            'financial': financialTrackingJson,
          },
        );
      } else {
        // Update
        final id = checkResult.first[0];
        await _connection!.execute(
          Sql.named('UPDATE users SET user_name = @name, quit_date = @quitDate, cigarettes_per_day = @cigs, financial_tracking_json = @financial WHERE user_id = @id'),
          parameters: {
            'id': id,
            'name': name,
            'quitDate': quitDate,
            'cigs': cigarettesPerDay,
            'financial': financialTrackingJson,
          },
        );
      }
    } catch (e) {
      print('Error saving user: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getUser() async {
    await _ensureConnection();
    if (_connection == null) return null;

    try {
      final result = await _connection!.execute('SELECT user_name, quit_date, cigarettes_per_day, financial_tracking_json FROM users LIMIT 1');
      
      if (result.isEmpty) return null;

      final row = result.first;
      return {
        'userName': row[0] as String,
        'quitDate': row[1] as DateTime?,
        'cigarettesPerDay': row[2] as int,
        'financialTrackingJson': row[3] as String?,
      };
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  Future<void> close() async {
    await _connection?.close();
  }
}