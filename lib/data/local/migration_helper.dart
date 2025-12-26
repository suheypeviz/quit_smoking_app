import 'package:shared_preferences/shared_preferences.dart';
import '../database/app_database.dart';
import '../../domain/models/financial_tracking.dart';
import 'dart:convert';

class MigrationHelper {
  static Future<void> migrateFromSharedPreferences(AppDatabase db) async {
    // Check if migration already done
    final profile = await db.getProfile();
    if (profile != null) {
      return; // Already migrated or database already has data
    }

    // Try to read from SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      
      DateTime? quitDate;
      int cigsPerDay = 0;
      String financialJson = '{}';
      String userName = 'Alex';

      // Migrate quit date
      final quitDateStr = prefs.getString('quitDateTime');
      if (quitDateStr != null) {
        quitDate = DateTime.tryParse(quitDateStr);
      }

      // Migrate cigarettes per day
      cigsPerDay = prefs.getInt('cigarettesPerDay') ?? 0;

      // Migrate financial tracking
      final financialStr = prefs.getString('financialTracking');
      if (financialStr != null) {
        financialJson = financialStr;
      } else {
        // Create default
        final defaultFinancial = FinancialTracking(
          frequency: SpendFrequency.daily,
          amount: 0,
          currencyCode: "USD",
        );
        financialJson = jsonEncode(defaultFinancial.toJson());
      }

      // Migrate user name
      userName = prefs.getString('userName') ?? 'Alex';

      // Save to database
      await db.updateProfile(
        quitDate: quitDate,
        cigarettesPerDay: cigsPerDay,
        financialTrackingJson: financialJson,
        userName: userName,
      );

      // Optional: Clear SharedPreferences after successful migration
      // Uncomment the line below if you want to clear old data after migration
      // await prefs.clear();
    } catch (e) {
      // If SharedPreferences doesn't exist or fails, just create default profile
      // This is fine for new installations
      await db.updateProfile(
        quitDate: null,
        cigarettesPerDay: 0,
        financialTrackingJson: jsonEncode(FinancialTracking(
          frequency: SpendFrequency.daily,
          amount: 0,
          currencyCode: "USD",
        ).toJson()),
        userName: 'Alex',
      );
    }
  }
}

