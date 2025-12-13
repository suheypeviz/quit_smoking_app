import 'milestone_status.dart';

class MilestoneView {
  final String label;
  final Duration at;
  final MilestoneStatus status;
  final double progressToThis; // 0..1 (progress towards this milestone)

  const MilestoneView({
    required this.label,
    required this.at,
    required this.status,
    required this.progressToThis,
  });
}
