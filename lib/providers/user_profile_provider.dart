import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/local_store.dart';
import '../data/repositories/user_repository.dart';
import '../domain/models/user_profile.dart';
import '../domain/models/financial_tracking.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(LocalStore());
});

final userProfileProvider = StateNotifierProvider<UserProfileNotifier, AsyncValue<UserProfile>>((ref) {
  return UserProfileNotifier(ref.read(userRepositoryProvider));
});

class UserProfileNotifier extends StateNotifier<AsyncValue<UserProfile>> {
  final UserRepository _repository;

  UserProfileNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    state = const AsyncValue.loading();
    try {
      final profile = await _repository.loadProfile();
      state = AsyncValue.data(profile);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateName(String name) async {
    await _repository.saveUserName(name);
    await loadProfile();
  }

  Future<void> updateQuitDate(DateTime? date) async {
    await _repository.saveQuitDate(date);
    await loadProfile();
  }

  Future<void> updateCigarettesPerDay(int count) async {
    await _repository.saveCigsPerDay(count);
    await loadProfile();
  }

  Future<void> updateFinancial(FinancialTracking financial) async {
    await _repository.saveFinancial(financial);
    await loadProfile();
  }
}

