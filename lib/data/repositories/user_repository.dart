import '../../data/local/local_store.dart';
import '../../domain/models/financial_tracking.dart';
import '../../domain/models/user_profile.dart';

class UserRepository {
  final LocalStore store;
  UserRepository(this.store);

  Future<UserProfile> loadProfile() async {
    final quit = await store.getQuitDate();
    final cigs = await store.getCigsPerDay();
    final fin = await store.getFinancial();
    return UserProfile(quitDateTime: quit, cigarettesPerDay: cigs, financialTracking: fin);
  }

  Future<void> saveQuitDate(DateTime? dt) => store.setQuitDate(dt);
  Future<void> saveCigsPerDay(int v) => store.setCigsPerDay(v);
  Future<void> saveFinancial(FinancialTracking v) => store.setFinancial(v);
}
