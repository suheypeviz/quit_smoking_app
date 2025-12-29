import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_profile_provider.dart';
import '../../providers/auth_provider.dart';
import '../../app/theme.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final cigsCtrl = TextEditingController(text: "0");
  bool saving = false;

  @override
  void dispose() {
    cigsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);

    return profileAsync.when(
      data: (profile) {
        if (cigsCtrl.text == "0" && profile.cigarettesPerDay > 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            cigsCtrl.text = profile.cigarettesPerDay.toString();
          });
        }

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text("Profile", style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),

              Text("Quit Date", style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                child: ListTile(
                  title: Text(
                    profile.quitDateTime == null
                        ? "Not set"
                        : "${profile.quitDateTime!.day}/${profile.quitDateTime!.month}/${profile.quitDateTime!.year}",
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () =>
                      _pickQuitDate(context, ref, profile.quitDateTime),
                ),
              ),

              const SizedBox(height: 16),
              Text(
                "Cigarettes per Day",
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: cigsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "0",
                ),
              ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: saving ? null : () => _save(context, ref),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.backgroundDark,
                ),
                child: saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Save"),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red,
                  elevation: 0,
                ),
                child: const Text("Logout"),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Future<void> _pickQuitDate(
    BuildContext context,
    WidgetRef ref,
    DateTime? currentDate,
  ) async {
    final now = DateTime.now();
    final initial = currentDate ?? now;
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: now,
      initialDate: initial.isAfter(now) ? now : initial,
    );
    if (d == null) return;

    // Keep time simple for MVP: set at noon local
    final newDate = DateTime(d.year, d.month, d.day, 12);
    await ref.read(userProfileProvider.notifier).updateQuitDate(newDate);
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    setState(() => saving = true);

    final cigs = int.tryParse(cigsCtrl.text) ?? 0;
    await ref
        .read(userProfileProvider.notifier)
        .updateCigarettesPerDay(cigs.clamp(0, 200));

    if (!mounted) return;
    setState(() => saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Saved")));
  }
}
