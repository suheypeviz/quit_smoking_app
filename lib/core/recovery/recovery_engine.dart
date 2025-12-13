import '../../domain/models/milestone_status.dart';
import '../../domain/models/milestone_view.dart';
import 'recovery_catalog.dart';
import 'recovery_metric.dart';

class RecoveryEngine {
  /// Overall progress for a metric based on time since quit.
  /// Uses the last milestone as "100%".
  static double metricProgress({
    required Duration sinceQuit,
    required RecoveryMetric metric,
  }) {
    final list = RecoveryCatalog.milestones[metric];
    if (list == null || list.isEmpty) return 0.0;

    final end = list.last.at.inSeconds;
    if (end <= 0) return 0.0;

    final p = sinceQuit.inSeconds / end;
    return p.clamp(0.0, 1.0);
  }

  /// Build a timeline with status flags (completed/current/upcoming) for a metric.
  static List<MilestoneView> metricTimeline({
    required Duration sinceQuit,
    required RecoveryMetric metric,
  }) {
    final list = RecoveryCatalog.milestones[metric] ?? const [];
    if (list.isEmpty) return const [];

    // Find "current" = first milestone not yet reached (or last if all reached)
    int currentIndex = list.indexWhere((m) => sinceQuit < m.at);
    if (currentIndex == -1) currentIndex = list.length - 1;

    final endSeconds = list.last.at.inSeconds == 0 ? 1 : list.last.at.inSeconds;

    return List.generate(list.length, (i) {
      final m = list[i];
      final status = (sinceQuit >= m.at)
          ? MilestoneStatus.completed
          : (i == currentIndex ? MilestoneStatus.current : MilestoneStatus.upcoming);

      final progressToThis = (sinceQuit.inSeconds / (m.at.inSeconds == 0 ? 1 : m.at.inSeconds))
          .clamp(0.0, 1.0);

      // If you prefer progressToThis normalized to final milestone:
      // final progressToThis = (sinceQuit.inSeconds / endSeconds).clamp(0.0, 1.0);

      return MilestoneView(
        label: m.label,
        at: m.at,
        status: status,
        progressToThis: progressToThis,
      );
    });
  }

  /// Build a timeline from an arbitrary list of (Duration,label) (e.g., Insight JSON timeline)
  static List<MilestoneView> fromDurations({
    required Duration sinceQuit,
    required List<(Duration at, String label)> milestones,
  }) {
    if (milestones.isEmpty) return const [];

    final sorted = [...milestones]..sort((a, b) => a.$1.compareTo(b.$1));
    int currentIndex = sorted.indexWhere((m) => sinceQuit < m.$1);
    if (currentIndex == -1) currentIndex = sorted.length - 1;

    return List.generate(sorted.length, (i) {
      final m = sorted[i];
      final status = (sinceQuit >= m.$1)
          ? MilestoneStatus.completed
          : (i == currentIndex ? MilestoneStatus.current : MilestoneStatus.upcoming);

      final progressToThis =
          (sinceQuit.inSeconds / (m.$1.inSeconds == 0 ? 1 : m.$1.inSeconds)).clamp(0.0, 1.0);

      return MilestoneView(label: m.$2, at: m.$1, status: status, progressToThis: progressToThis);
    });
  }
}
