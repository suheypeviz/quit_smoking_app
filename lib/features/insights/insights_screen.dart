import 'package:flutter/material.dart';
import '../../data/local/asset_loader.dart';
import '../../data/repositories/insights_repository.dart';
import '../../domain/models/health_insight.dart';
import 'insight_detail_screen.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});
  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  final repo = InsightsRepository(AssetLoader());
  String selectedCategory = "all";
  late Future<List<HealthInsight>> future;

  @override
  void initState() {
    super.initState();
    future = repo.getInsights();
  }

  @override
  Widget build(BuildContext context) {
    final categories = const [
      ("all", "All"),
      ("sleep", "Sleep"),
      ("lungs", "Lungs"),
      ("mood", "Mood"),
      ("heart", "Heart"),
      ("physical", "Physical"),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Health Insights")),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: categories.map((c) {
                final active = selectedCategory == c.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: active,
                    label: Text(c.$2),
                    onSelected: (_) => setState(() => selectedCategory = c.$1),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<HealthInsight>>(
              future: future,
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final all = snap.data!;
                final filtered = selectedCategory == "all"
                    ? all
                    : all.where((i) => i.categoryIds.contains(selectedCategory)).toList();

                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final item = filtered[idx];
                    return ListTile(
                      tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      title: Text(item.title),
                      subtitle: Text(item.subtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => InsightDetailScreen(insight: item)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
