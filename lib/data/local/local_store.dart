import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/financial_tracking.dart';

class LocalStore {
  static const _kQuitDate = "quitDateTime";
  static const _kCigsPerDay = "cigarettesPerDay";
  static const _kFinancial = "financialTracking";
  static const _kUserName = "userName";

  Future<void> setQuitDate(DateTime? dt) async {
    final sp = await SharedPreferences.getInstance();
    if (dt == null) {
      await sp.remove(_kQuitDate);
    } else {
      await sp.setString(_kQuitDate, dt.toIso8601String());
    }
  }

  Future<DateTime?> getQuitDate() async {
    final sp = await SharedPreferences.getInstance();
    final v = sp.getString(_kQuitDate);
    return v == null ? null : DateTime.tryParse(v);
    }

  Future<void> setCigsPerDay(int value) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setInt(_kCigsPerDay, value);
  }

  Future<int> getCigsPerDay() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getInt(_kCigsPerDay) ?? 0;
  }

  Future<void> setFinancial(FinancialTracking value) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kFinancial, jsonEncode(value.toJson()));
  }

  Future<FinancialTracking> getFinancial() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kFinancial);
    if (raw == null) {
      return FinancialTracking(frequency: SpendFrequency.daily, amount: 0, currencyCode: "USD");
    }
    return FinancialTracking.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> setUserName(String name) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kUserName, name);
  }

  Future<String> getUserName() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kUserName) ?? 'Alex';
  }
}
