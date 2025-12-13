import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/local_store.dart';
import '../data/repositories/user_repository.dart';
import '../domain/models/user_profile.dart';
import '../domain/models/financial_tracking.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(LocalStore());
});

final userProfileProvider = AsyncNotifierProvider<UserProfileNotifier, UserProfile>(() {
  return UserProfileNotifier();
});

class UserProfileNotifier extends AsyncNotifier<UserProfile> {
  UserRepository get _repository => ref.read(userRepositoryProvider);

  @override
  Future<UserProfile> build() async {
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
}

