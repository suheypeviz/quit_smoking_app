import 'package:flutter/material.dart';
import '../../domain/models/health_insight.dart';
// Optional: url_launcher for evidence links

class InsightDetailScreen extends StatelessWidget {
  final HealthInsight insight;
  const InsightDetailScreen({super.key, required this.insight});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Insight")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(insight.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(insight.subtitle),
          const SizedBox(height: 16),

          Text("The Science", style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...insight.science.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text("• $p"),
              )),

          const SizedBox(height: 16),
          Text("Recovery Timeline", style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...insight.timeline.map((t) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.circle, size: 10),
                title: Text(t.label),
                subtitle: Text("After ~${t.toDuration().inHours} hours"),
              )),

          const SizedBox(height: 16),
          Text("Evidence & Sources", style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...insight.evidenceLinks.map((e) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(e.title),
                subtitle: Text(e.publisher),
                trailing: const Icon(Icons.open_in_new),
                onTap: () {
                  // Use url_launcher to open e.url
                  launchUrl(Uri.parse(e.url), mode: LaunchMode.externalApplication);
                },
              )),
        ],
      ),
    );
  }
}
