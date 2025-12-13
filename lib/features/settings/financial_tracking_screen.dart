import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_profile_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../domain/models/financial_tracking.dart';
import '../../app/theme.dart';

class FinancialTrackingScreen extends ConsumerStatefulWidget {
  const FinancialTrackingScreen({super.key});

  @override
  ConsumerState<FinancialTrackingScreen> createState() => _FinancialTrackingScreenState();
}

class _FinancialTrackingScreenState extends ConsumerState<FinancialTrackingScreen> {
  SpendFrequency frequency = SpendFrequency.daily;
  String currency = "USD";
  final amountCtrl = TextEditingController(text: "0.00");
  bool saving = false;

  @override
  void dispose() {
    amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);

    return profileAsync.when(
      data: (profile) {
        // Initialize fields if not already set
        if (amountCtrl.text == "0.00" && profile.financialTracking.amount > 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setState(() {
              frequency = profile.financialTracking.frequency;
              currency = profile.financialTracking.currencyCode;
              amountCtrl.text = profile.financialTracking.amount.toStringAsFixed(2);
            });
          });
        }

        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          body: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF111814)),
                        onPressed: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        // Navigate to home screen via bottom navigation
                        ref.read(bottomNavIndexProvider.notifier).state = 0;
                      }
                        },
                      ),
                      Expanded(
                        child: Text(
                          'Settings',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                        ),
                      ),
                      const SizedBox(width: 48), // Balance for back button
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Header Section
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.savings,
                              color: AppTheme.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Financial Tracking',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Track your savings by entering how much you typically spent on smoking. This helps calculate your progress.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.grey.shade600,
                              fontSize: 16,
                              height: 1.5,
                            ),
                      ),

                      const SizedBox(height: 32),

                      // Frequency Selector
                      Text(
                        'Spending Frequency',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildFrequencyOption('Daily', SpendFrequency.daily),
                            ),
                            Expanded(
                              child: _buildFrequencyOption('Weekly', SpendFrequency.weekly),
                            ),
                            Expanded(
                              child: _buildFrequencyOption('Per Pack', SpendFrequency.perPack),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Amount Input
                      Text(
                        'Amount',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Focus(
                          onFocusChange: (hasFocus) {
                            // Update border color on focus if needed
                          },
                          child: Row(
                            children: [
                              const SizedBox(width: 16),
                              Icon(
                                Icons.attach_money,
                                color: Colors.grey.shade400,
                                size: 32,
                              ),
                              Expanded(
                                child: TextField(
                                  controller: amountCtrl,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -1,
                                      ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: '0.00',
                                    hintStyle: TextStyle(
                                      color: Colors.grey.shade300,
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                  ),
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.only(right: 16),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      currency,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.expand_more,
                                      size: 16,
                                      color: Colors.grey.shade600,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          'Based on average prices in your region.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ),

                      const Spacer(),

                      // Save Button
                      Padding(
                        padding: const EdgeInsets.only(top: 24, bottom: 16),
                        child: SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: saving ? null : () => _save(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: AppTheme.backgroundDark,
                              elevation: 0,
                              shadowColor: AppTheme.primary.withOpacity(0.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ).copyWith(
                              elevation: WidgetStateProperty.all(4),
                              shadowColor: WidgetStateProperty.all(
                                AppTheme.primary.withOpacity(0.2),
                              ),
                            ),
                            child: saving
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.backgroundDark),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Save Changes',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.backgroundDark,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        Icons.check,
                                        color: AppTheme.backgroundDark,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),

                      // Privacy Note
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        child: Text(
                          'We use this data to calculate how much money you save every hour you stay smoke-free. Your data stays on your device.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade400,
                            height: 1.5,
                          ),
                        ),
                      ),

                      const SizedBox(height: 100), // Space for bottom nav
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildFrequencyOption(String label, SpendFrequency value) {
    final isSelected = frequency == value;
    return GestureDetector(
      onTap: () => setState(() => frequency = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected ? const Color(0xFF111814) : Colors.grey.shade500,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    setState(() => saving = true);
    final amount = double.tryParse(amountCtrl.text.replaceAll(",", ".")) ?? 0.0;

    await ref.read(userProfileProvider.notifier).updateFinancial(FinancialTracking(
      frequency: frequency,
      amount: amount,
      currencyCode: currency,
    ));

    if (!mounted) return;
    setState(() => saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Saved"),
        backgroundColor: AppTheme.primary,
      ),
    );
  }
}
