class TimelineEvent {
  final int afterMinutes;
  final int afterHours;
  final int afterDays;
  final int afterWeeks;
  final String label;

  TimelineEvent({
    required this.afterMinutes,
    required this.afterHours,
    required this.afterDays,
    required this.afterWeeks,
    required this.label,
  });

  factory TimelineEvent.fromJson(Map<String, dynamic> json) => TimelineEvent(
        afterMinutes: (json["afterMinutes"] as int?) ?? 0,
        afterHours: (json["afterHours"] as int?) ?? 0,
        afterDays: (json["afterDays"] as int?) ?? 0,
        afterWeeks: (json["afterWeeks"] as int?) ?? 0,
        label: json["label"] as String,
      );

  Duration toDuration() {
    final totalMinutes =
        afterMinutes + (afterHours * 60) + (afterDays * 24 * 60) + (afterWeeks * 7 * 24 * 60);
    return Duration(minutes: totalMinutes);
  }
}
