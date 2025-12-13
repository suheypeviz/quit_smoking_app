import 'financial_tracking.dart';

class UserProfile {
  final DateTime? quitDateTime;
  final int cigarettesPerDay;
  final FinancialTracking financialTracking;
  final String name;

  UserProfile({
    required this.quitDateTime,
    required this.cigarettesPerDay,
    required this.financialTracking,
    this.name = 'Alex',
  });

  UserProfile copyWith({
    DateTime? quitDateTime,
    int? cigarettesPerDay,
    FinancialTracking? financialTracking,
    String? name,
  }) =>
      UserProfile(
        quitDateTime: quitDateTime ?? this.quitDateTime,
        cigarettesPerDay: cigarettesPerDay ?? this.cigarettesPerDay,
        financialTracking: financialTracking ?? this.financialTracking,
        name: name ?? this.name,
      );
}
