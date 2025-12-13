class InsightCategory {
  final String id;
  final String label;
  final String iconKey;

  InsightCategory({required this.id, required this.label, required this.iconKey});

  factory InsightCategory.fromJson(Map<String, dynamic> json) => InsightCategory(
        id: json["id"] as String,
        label: json["label"] as String,
        iconKey: (json["icon"] as String?) ?? "grid_view",
      );
}
