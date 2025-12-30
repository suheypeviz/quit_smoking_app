import 'financial_tracking.dart';

class UserProfile {
  final DateTime? quitDateTime;
  final int cigarettesPerDay;
  final FinancialTracking financialTracking;
  final String name;
  final String? profilePictureUrl;

  UserProfile({
    required this.quitDateTime,
    required this.cigarettesPerDay,
    required this.financialTracking,
    this.name = 'Alex',
    this.profilePictureUrl,
  });

  UserProfile copyWith({
    DateTime? quitDateTime,
    int? cigarettesPerDay,
    FinancialTracking? financialTracking,
    String? name,
    String? profilePictureUrl,
  }) =>
      UserProfile(
        quitDateTime: quitDateTime ?? this.quitDateTime,
        cigarettesPerDay: cigarettesPerDay ?? this.cigarettesPerDay,
        financialTracking: financialTracking ?? this.financialTracking,
        name: name ?? this.name,
        profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      );
}
