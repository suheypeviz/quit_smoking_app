import 'evidence_link.dart';
import 'timeline_event.dart';

class HealthInsight {
  final String id;
  final List<String> categoryIds;
  final String title;
  final String subtitle;
  final String heroImageKey;
  final List<String> science;
  final List<TimelineEvent> timeline;
  final List<EvidenceLink> evidenceLinks;

  HealthInsight({
    required this.id,
    required this.categoryIds,
    required this.title,
    required this.subtitle,
    required this.heroImageKey,
    required this.science,
    required this.timeline,
    required this.evidenceLinks,
  });

  factory HealthInsight.fromJson(Map<String, dynamic> json) => HealthInsight(
        id: json["id"] as String,
        categoryIds: (json["categoryIds"] as List<dynamic>? ?? []).cast<String>(),
        title: json["title"] as String,
        subtitle: json["subtitle"] as String,
        heroImageKey: (json["heroImageKey"] as String?) ?? "",
        science: (json["science"] as List<dynamic>? ?? []).cast<String>(),
        timeline: ((json["timeline"] as List<dynamic>? ?? const []) as List)
            .map((e) => TimelineEvent.fromJson(e as Map<String, dynamic>))
            .toList(),
        evidenceLinks: ((json["evidenceLinks"] as List<dynamic>? ?? const []) as List)
            .map((e) => EvidenceLink.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
