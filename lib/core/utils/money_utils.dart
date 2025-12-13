import '../../domain/models/financial_tracking.dart';

class MoneyUtils {
  static double spendPerDay({
    required FinancialTracking fin,
    required int cigarettesPerDay,
    int cigsPerPack = 20,
  }) {
    switch (fin.frequency) {
      case SpendFrequency.daily:
        return fin.amount;
      case SpendFrequency.weekly:
        return fin.amount / 7.0;
      case SpendFrequency.perPack:
        final packsPerDay = cigarettesPerDay <= 0 ? 0.0 : (cigarettesPerDay / cigsPerPack);
        return fin.amount * packsPerDay;
    }
  }

  static double totalSaved({
    required DateTime quitDateTime,
    required DateTime now,
    required double spendPerDay,
  }) {
    final diff = now.difference(quitDateTime);
    final perHour = spendPerDay / 24.0;
    return (diff.inHours * perHour).clamp(0.0, double.infinity);
  }
}
