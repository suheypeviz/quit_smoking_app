import 'financial_tracking.dart';

class UserProfile {
  final DateTime? quitDateTime;
  final int cigarettesPerDay;
  final FinancialTracking financialTracking;

  UserProfile({
    required this.quitDateTime,
    required this.cigarettesPerDay,
    required this.financialTracking,
  });

  UserProfile copyWith({
    DateTime? quitDateTime,
    int? cigarettesPerDay,
    FinancialTracking? financialTracking,
  }) =>
      UserProfile(
        quitDateTime: quitDateTime ?? this.quitDateTime,
        cigarettesPerDay: cigarettesPerDay ?? this.cigarettesPerDay,
        financialTracking: financialTracking ?? this.financialTracking,
      );
}
