import 'package:flutter/material.dart';
import '../../data/local/local_store.dart';
import '../../data/repositories/user_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final UserRepository userRepo;

  DateTime? quitDate;
  final cigsCtrl = TextEditingController(text: "0");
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
      quitDate = p.quitDateTime;
      cigsCtrl.text = p.cigarettesPerDay.toString();
    });
  }

  @override
  void dispose() {
    cigsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickQuitDate() async {
    final now = DateTime.now();
    final initial = quitDate ?? now;
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: now,
      initialDate: initial.isAfter(now) ? now : initial,
    );
    if (d == null) return;

    // Keep time simple for MVP: set at noon local
    setState(() => quitDate = DateTime(d.year, d.month, d.day, 12));
  }

  Future<void> _save() async {
    setState(() => saving = true);

    final cigs = int.tryParse(cigsCtrl.text) ?? 0;
    await userRepo.saveCigsPerDay(cigs.clamp(0, 200));
    await userRepo.saveQuitDate(quitDate);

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
          Text("Profile", style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),

          Text("Quit Date", style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            child: ListTile(
              title: Text(quitDate == null
                  ? "Not set"
