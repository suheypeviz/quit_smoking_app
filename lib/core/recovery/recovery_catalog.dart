import 'recovery_metric.dart';

class RecoveryMilestone {
  final Duration at;
  final String label;

  const RecoveryMilestone({required this.at, required this.label});
}

/// Curated milestone sets (MVP).
/// You can expand these over time and attach sources in your insight JSON.
class RecoveryCatalog {
  static const Map<RecoveryMetric, List<RecoveryMilestone>> milestones = {
    RecoveryMetric.carbonMonoxide: [
      RecoveryMilestone(at: Duration(hours: 12), label: "Carbon monoxide level drops toward normal."),
    ],
    RecoveryMetric.oxygen: [
      RecoveryMilestone(at: Duration(hours: 12), label: "Blood oxygen levels improve as CO falls."),
    ],
    RecoveryMetric.nicotineWithdrawal: [
      RecoveryMilestone(at: Duration(hours: 24), label: "Nicotine levels drop significantly."),
      RecoveryMilestone(at: Duration(hours: 72), label: "Many withdrawal symptoms peak/shift after ~3 days."),
    ],
    RecoveryMetric.tasteSmell: [
      RecoveryMilestone(at: Duration(days: 2), label: "Taste & smell begin improving."),
      RecoveryMilestone(at: Duration(days: 14), label: "Noticeable taste & smell improvements for many people."),
    ],
    RecoveryMetric.circulation: [
      RecoveryMilestone(at: Duration(days: 14), label: "Circulation begins improving (range start)."),
      RecoveryMilestone(at: Duration(days: 84), label: "Circulation improves significantly (range end)."), // 12 weeks
    ],
    RecoveryMetric.lungFunction: [
      RecoveryMilestone(at: Duration(days: 14), label: "Breathing may feel easier (range start)."),
      RecoveryMilestone(at: Duration(days: 84), label: "Lung function improvement is more noticeable (range end)."),
    ],
  };
}
