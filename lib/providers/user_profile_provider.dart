import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database/database_service.dart';
import '../data/repositories/user_repository.dart';
import '../domain/models/user_profile.dart' as domain;
import '../domain/models/financial_tracking.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  final db = DatabaseService();
  // Connection is handled automatically on first request via _ensureConnection(),
  // but we can trigger it here explicitly to start early (fire and forget).
  // If connection fails, it will be retried on first database operation.
  db.connect().catchError((e) {
    print('Initial database connection attempt failed: $e');
    print('Connection will be retried on first database operation');
  });
  ref.onDispose(() => db.close());
  return db;
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref.read(databaseServiceProvider));
});

final userProfileProvider =
    AsyncNotifierProvider<UserProfileNotifier, domain.UserProfile>(() {
      return UserProfileNotifier();
    });

class UserProfileNotifier extends AsyncNotifier<domain.UserProfile> {
  UserRepository get _repository => ref.read(userRepositoryProvider);

  @override
  Future<domain.UserProfile> build() async {
    return await _repository.loadProfile();
  }

  Future<void> updateName(String name) async {
    await _repository.saveUserName(name);
    state = await AsyncValue.guard(() => _repository.loadProfile());
  }

  Future<void> updateQuitDate(DateTime? date) async {
    await _repository.saveQuitDate(date);
    state = await AsyncValue.guard(() => _repository.loadProfile());
  }

  Future<void> updateCigarettesPerDay(int count) async {
    await _repository.saveCigsPerDay(count);
    state = await AsyncValue.guard(() => _repository.loadProfile());
  }

  Future<void> updateFinancial(FinancialTracking financial) async {
    await _repository.saveFinancial(financial);
    state = await AsyncValue.guard(() => _repository.loadProfile());
  }

  Future<void> updateProfilePictureUrl(String? url) async {
    await _repository.saveProfilePictureUrl(url);
    state = await AsyncValue.guard(() => _repository.loadProfile());
  }
}
