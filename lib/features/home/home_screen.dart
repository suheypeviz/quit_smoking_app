import 'package:flutter/material.dart';
import '../../data/local/asset_loader.dart';
import '../../data/local/local_store.dart';
import '../../data/repositories/quotes_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../core/utils/money_utils.dart';
import '../../domain/models/quote.dart';
import '../../domain/models/user_profile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final QuotesRepository quotesRepo;
  late final UserRepository userRepo;

  Quote? quote;
  UserProfile? profile;

  @override
  void initState() {
    super.initState();
    quotesRepo = QuotesRepository(AssetLoader());
    userRepo = UserRepository(LocalStore());
    _load();
  }

  Future<void> _load() async {
    final p = await userRepo.loadProfile();
    final q = await quotesRepo.getQuoteOfTheDay(DateTime.now());
    if (!mounted) return;
    setState(() {
      profile = p;
      quote = q;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = profile;

    final quit = p?.quitDateTime;
    final now = DateTime.now();
    final smokeFree = (quit == null) ? Duration.zero : now.difference(quit);
    final days = smokeFree.inDays.clamp(0, 99999);

    final fin = p?.financialTracking;
    final cigs = p?.cigarettesPerDay ?? 0;

    final spendPerDay = (quit == null || fin == null)
        ? 0.0
        : MoneyUtils.spendPerDay(fin: fin, cigarettesPerDay: cigs);

    final totalSaved = (quit == null)
        ? 0.0
        : MoneyUtils.totalSaved(quitDateTime: quit, now: now, spendPerDay: spendPerDay);

    // “Recovery” progress examples (simple time-based heuristics for MVP)
    final oxygenProgress = _clamp01(smokeFree.inHours / 12.0); // ~12h milestone
    final nicotineProgress = _clamp01(smokeFree.inDays / 3.0); // e.g. 72h
    final tasteSmellProgress = _clamp01(smokeFree.inDays / 14.0); // ~2 weeks

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Text("Home", style: Theme.of(context).textTheme.headlineSmall),
                const Spacer(),
                IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
              ],
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _statCard(
                  context,
                  title: "Smoke-free",
                  value: "$days",
                  sub: "days",
                  icon: Icons.timelapse,
                ),
                _statCard(
                  context,
                  title: "Money saved",
                  value: "${fin?.currencyCode ?? "USD"} ${totalSaved.toStringAsFixed(0)}",
                  sub: fin == null ? "set in Financial" : "+ ${_perDayLabel(spendPerDay)} / day",
                  icon: Icons.savings_outlined,
                ),
              ],
            ),

            const SizedBox(height: 16),
            _quoteCard(context, quote),

            const SizedBox(height: 16),
            Text("Health Recovery", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),

            _progressRow(context, "Oxygen Levels", oxygenProgress),
            const SizedBox(height: 8),
            _progressRow(context, "Nicotine Expelled", nicotineProgress),
            const SizedBox(height: 8),
            _progressRow(context, "Taste & Smell", tasteSmellProgress, accent: true),

            const SizedBox(height: 20),
            _hintCard(context),
          ],
        ),
      ),
    );
  }

  static double _clamp01(double v) => v.clamp(0.0, 1.0);

  String _perDayLabel(double spendPerDay) => spendPerDay.toStringAsFixed(2);

  Widget _statCard(BuildContext context,
      {required String title, required String value, required String sub, required IconData icon}) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 360,
      child: Card(
        elevation: 0,
        color: cs.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: cs.surface,
                child: Icon(icon),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 4),
                    Text(value, style: Theme.of(context).textTheme.titleLarge),
                    Text(sub, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quoteCard(BuildContext context, Quote? q) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Daily Motivation", style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 10),
            Text(
              q == null ? "Add quotes.json to see your quote of the day." : "“${q.text}”",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(q?.author ?? "", style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ),
      ),
    );
  }

  Widget _progressRow(BuildContext context, String label, double value, {bool accent = false}) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(label, style: Theme.of(context).textTheme.labelLarge),
                const Spacer(),
                Text("${(value * 100).round()}%")
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: value,
              minHeight: 10,
              borderRadius: BorderRadius.circular(999),
              backgroundColor: cs.surface,
            ),
          ],
        ),
      ),
    );
  }

  Widget _hintCard(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          "Tip: Set your quit date and cigarettes/day in Profile, and spending in Financial to unlock accurate money & recovery estimates.",
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
