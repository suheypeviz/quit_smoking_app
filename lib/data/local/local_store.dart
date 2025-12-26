import 'dart:convert';
import '../database/app_database.dart';
import '../../domain/models/financial_tracking.dart';

class LocalStore {
  final AppDatabase _db;

  LocalStore(this._db);

  Future<void> setQuitDate(DateTime? dt) async {
    await _db.updateProfile(quitDate: dt);
  }

  Future<DateTime?> getQuitDate() async {
    final profile = await _db.getProfile();
    return profile?.quitDate;
  }

  Future<void> setCigsPerDay(int value) async {
    await _db.updateProfile(cigarettesPerDay: value);
  }

  Future<int> getCigsPerDay() async {
    final profile = await _db.getProfile();
    return profile?.cigarettesPerDay ?? 0;
  }

  Future<void> setFinancial(FinancialTracking value) async {
    await _db.updateProfile(financialTrackingJson: jsonEncode(value.toJson()));
  }

  Future<FinancialTracking> getFinancial() async {
    final profile = await _db.getProfile();
    if (profile == null || profile.financialTrackingJson.isEmpty) {
      return FinancialTracking(
        frequency: SpendFrequency.daily,
        amount: 0,
        currencyCode: "USD",
      );
    }
    return FinancialTracking.fromJson(
      jsonDecode(profile.financialTrackingJson) as Map<String, dynamic>,
    );
  }

  Future<void> setUserName(String name) async {
    await _db.updateProfile(userName: name);
  }

  Future<String> getUserName() async {
    final profile = await _db.getProfile();
    return profile?.userName ?? 'Alex';
  }
}
