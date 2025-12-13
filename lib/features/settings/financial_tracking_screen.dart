import 'package:flutter/material.dart';
import '../../data/local/local_store.dart';
import '../../data/repositories/user_repository.dart';
import '../../domain/models/financial_tracking.dart';

class FinancialTrackingScreen extends StatefulWidget {
  const FinancialTrackingScreen({super.key});

  @override
  State<FinancialTrackingScreen> createState() => _FinancialTrackingScreenState();
}

class _FinancialTrackingScreenState extends State<FinancialTrackingScreen> {
  late final UserRepository userRepo;

  SpendFrequency frequency = SpendFrequency.daily;
  String currency = "USD";
  final amountCtrl = TextEditingController(text: "0");

  bool saving = false;

  @override
  void initState() {
    super.initState();
    userRepo = UserRepository(LocalStore());
    _load();
  }

  Future<void> _load() async {
    final p = await userRepo.loadProfile();
    if (!mounted) return;
    setState(() {
      frequency = p.financialTracking.frequency;
      currency = p.financialTracking.currencyCode;
      amountCtrl.text = p.financialTracking.amount.toStringAsFixed(2);
    });
  }

  @override
  void dispose() {
    amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => saving = true);
    final amount = double.tryParse(amountCtrl.text.replaceAll(",", ".")) ?? 0.0;

    await userRepo.saveFinancial(FinancialTracking(
      frequency: frequency,
      amount: amount,
      currencyCode: currency,
    ));

    if (!mounted) return;
    setState(() => saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Saved")));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text("Financial Tracking", style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            "Track your savings by entering what you typically spent on smoking.",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),

          Text("Spending Frequency", style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 10),
          SegmentedButton<SpendFrequency>(
            segments: const [
              ButtonSegment(value: SpendFrequency.daily, label: Text("Daily")),
              ButtonSegment(value: SpendFrequency.weekly, label: Text("Weekly")),
              ButtonSegment(value: SpendFrequency.perPack, label: Text("Per Pack")),
            ],
            selected: {frequency},
            onSelectionChanged: (s) => setState(() => frequency = s.first),
          ),

          const SizedBox(height: 16),
          Text("Amount", style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    prefixText: "\$ ",
                    border: OutlineInputBorder(),
                    hintText: "0.00",
                  ),
                ),
              ),
              const SizedBox(width: 12),
