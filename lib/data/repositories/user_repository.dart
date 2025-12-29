import 'dart:convert';
import '../database/database_service.dart';
import '../../domain/models/financial_tracking.dart';
import '../../domain/models/user_profile.dart';
import '../../core/utils/hash_util.dart';

class UserRepository {
  final DatabaseService _db;
  UserRepository(this._db);

  Future<UserProfile> loadProfile() async {
    final data = await _db.getUser();
    if (data == null) {
      // Return default profile
      return UserProfile(
        quitDateTime: null,
        cigarettesPerDay: 0,
        financialTracking: FinancialTracking(
          frequency: SpendFrequency.daily,
          amount: 0,
          currencyCode: "USD",
        ),
        name: 'Alex',
      );
    }

    final financialJson = data['financialTrackingJson'] as String?;
    FinancialTracking financial;
    if (financialJson != null && financialJson.isNotEmpty) {
      financial = FinancialTracking.fromJson(jsonDecode(financialJson));
    } else {
      financial = FinancialTracking(
        frequency: SpendFrequency.daily,
        amount: 0,
        currencyCode: "USD",
      );
    }

    return UserProfile(
      quitDateTime: data['quitDate'] as DateTime?,
      cigarettesPerDay: data['cigarettesPerDay'] as int? ?? 0,
      financialTracking: financial,
      name: data['userName'] as String? ?? 'Alex',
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

  Future<bool> login(String username, String password) async {
    final hash = hashPassword(password);
    final user = await _db.login(username, hash);
    return user != null;
  }

  Future<bool> register(String username, String password) async {
    if (await _db.checkUserExists(username)) {
      return false;
    }
    final hash = hashPassword(password);
    await _db.registerUser(
      name: username,
      passwordHash: hash,
      quitDate: null,
    );
    return true;
  }

  Future<void> _saveProfile(UserProfile profile) async {
    await _db.saveUser(
      name: profile.name,
      quitDate: profile.quitDateTime,
      cigarettesPerDay: profile.cigarettesPerDay,
      financialTrackingJson: jsonEncode(profile.financialTracking.toJson()),
    );
  }
}
