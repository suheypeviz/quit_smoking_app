enum SpendFrequency { daily, weekly, perPack }

class FinancialTracking {
  final SpendFrequency frequency;
  final double amount;
  final String currencyCode;

  FinancialTracking({required this.frequency, required this.amount, required this.currencyCode});

  Map<String, dynamic> toJson() => {
        "frequency": frequency.name,
        "amount": amount,
        "currencyCode": currencyCode,
      };

  factory FinancialTracking.fromJson(Map<String, dynamic> json) => FinancialTracking(
        frequency: SpendFrequency.values.firstWhere(
          (e) => e.name == (json["frequency"] as String? ?? "daily"),
          orElse: () => SpendFrequency.daily,
        ),
        amount: (json["amount"] as num? ?? 0).toDouble(),
        currencyCode: (json["currencyCode"] as String? ?? "USD"),
      );
}
