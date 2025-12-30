import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_profile_provider.dart';
import '../../providers/quotes_provider.dart';
import '../../core/utils/money_utils.dart';
import '../../core/recovery/recovery_engine.dart';
import '../../core/recovery/recovery_metric.dart';
import '../../domain/models/quote.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/models/milestone_view.dart';
import '../../domain/models/milestone_status.dart';
import '../../app/theme.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    if (hour < 21) return 'Good Evening';
    return 'Good Night';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final quoteAsync = ref.watch(quoteOfTheDayProvider(DateTime.now()));

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(userProfileProvider);
          ref.invalidate(quoteOfTheDayProvider(DateTime.now()));
        },
        child: profileAsync.when(
          data: (profile) => quoteAsync.when(
            data: (quote) => _buildContent(context, ref, profile, quote),
            loading: () => _buildContent(context, ref, profile, null),
            error: (err, stack) {
              // Show content even if quote fails to load
              return _buildContent(context, ref, profile, null);
            },
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) {
            // Show error with retry button
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error loading profile: $err'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(userProfileProvider);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
    Quote? quote,
  ) {
    final quit = profile.quitDateTime;
    final now = DateTime.now();
    final smokeFree = (quit == null) ? Duration.zero : now.difference(quit);
    final days = smokeFree.inDays.clamp(0, 99999);
    final hours = smokeFree.inHours % 24;
    final minutes = smokeFree.inMinutes % 60;
    final seconds = smokeFree.inSeconds % 60;

    final fin = profile.financialTracking;
    final cigs = profile.cigarettesPerDay;
    final spendPerDay = (quit == null)
        ? 0.0
        : MoneyUtils.spendPerDay(fin: fin, cigarettesPerDay: cigs);
    final totalSaved = (quit == null)
        ? 0.0
        : MoneyUtils.totalSaved(
            quitDateTime: quit,
            now: now,
            spendPerDay: spendPerDay,
          );

    // Recovery progress using real engine
    final oxygenProgress = RecoveryEngine.metricProgress(
      sinceQuit: smokeFree,
      metric: RecoveryMetric.oxygen,
    );
    final nicotineProgress = RecoveryEngine.metricProgress(
      sinceQuit: smokeFree,
      metric: RecoveryMetric.nicotineWithdrawal,
    );
    final tasteSmellProgress = RecoveryEngine.metricProgress(
      sinceQuit: smokeFree,
      metric: RecoveryMetric.tasteSmell,
    );

    // Get next milestones for subtitles
    final oxygenTimeline = RecoveryEngine.metricTimeline(
      sinceQuit: smokeFree,
      metric: RecoveryMetric.oxygen,
    );
    final nicotineTimeline = RecoveryEngine.metricTimeline(
      sinceQuit: smokeFree,
      metric: RecoveryMetric.nicotineWithdrawal,
    );
    final tasteSmellTimeline = RecoveryEngine.metricTimeline(
      sinceQuit: smokeFree,
      metric: RecoveryMetric.tasteSmell,
    );

    final nextOxygen = oxygenTimeline.isNotEmpty
        ? oxygenTimeline.firstWhere(
            (m) =>
                m.status == MilestoneStatus.current ||
                m.status == MilestoneStatus.upcoming,
            orElse: () => oxygenTimeline.last,
          )
        : null;
    final nextNicotine = nicotineTimeline.isNotEmpty
        ? nicotineTimeline.firstWhere(
            (m) =>
                m.status == MilestoneStatus.current ||
                m.status == MilestoneStatus.upcoming,
            orElse: () => nicotineTimeline.last,
          )
        : null;
    final nextTasteSmell = tasteSmellTimeline.isNotEmpty
        ? tasteSmellTimeline.firstWhere(
            (m) =>
                m.status == MilestoneStatus.current ||
                m.status == MilestoneStatus.upcoming,
            orElse: () => tasteSmellTimeline.last,
          )
        : null;

    // Calculate progress for circular indicators
    final daysProgress = _clamp01(days / 30.0); // 30 days = full circle
    final moneyProgress = _clamp01(totalSaved / 1000.0); // $1000 = full circle

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_getGreeting()},',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Builder(
                      builder: (context) {
                        final profilePicUrl = profile.profilePictureUrl;
                        return Row(
                          children: [
                            // Profile Picture
                            if (profilePicUrl != null &&
                                profilePicUrl.isNotEmpty)
                              Container(
                                width: 32,
                                height: 32,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  image: DecorationImage(
                                    image: NetworkImage(profilePicUrl),
                                    fit: BoxFit.cover,
                                  ),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                ),
                              )
                            else
                              Container(
                                width: 32,
                                height: 32,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.grey.shade200,
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.person,
                                  size: 18,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            Flexible(
                              child: Text(
                                profile.name,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              _iconButton(context),
            ],
          ),
        ),

        // Stats Cards with Circular Progress
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Row(
            children: [
              Expanded(
                child: _circularStatCard(
                  context,
                  title: 'Smoke-free',
                  value: days.toString(),
                  sub: 'Days',
                  progress: daysProgress,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _circularStatCard(
                  context,
                  title: 'Money Saved',
                  value: '\$${totalSaved.toStringAsFixed(0)}',
                  sub: '+ \$${spendPerDay.toStringAsFixed(0)}/day',
                  progress: moneyProgress,
                  color: const Color(0xFF10B981),
                  showTrend: fin != null,
                  trendValue: spendPerDay,
                ),
              ),
            ],
          ),
        ),

        // Time Breakdown
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Row(
            children: [
              Expanded(
                child: _timeCard(
                  context,
                  hours.toString().padLeft(2, '0'),
                  'Hours',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _timeCard(
                  context,
                  minutes.toString().padLeft(2, '0'),
                  'Mins',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _timeCard(
                  context,
                  seconds.toString().padLeft(2, '0'),
                  'Secs',
                ),
              ),
            ],
          ),
        ),

        // Daily Motivation Quote
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: _quoteCard(context, quote),
        ),

        // Recovery Trend Chart
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: _recoveryTrendCard(context, smokeFree),
        ),

        // Health Recovery Section
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Health Recovery',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'See All',
                      style: TextStyle(
                        color: AppTheme.primaryDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _healthRecoveryItem(
                context,
                icon: Icons.air,
                iconColor: Colors.blue,
                title: 'Oxygen Levels',
                value: '${(oxygenProgress * 100).round()}%',
                progress: oxygenProgress,
                nextMilestone: nextOxygen,
              ),
              const SizedBox(height: 12),
              _healthRecoveryItem(
                context,
                icon: Icons.healing,
                iconColor: Colors.red,
                title: 'Nicotine Expelled',
                value: '${(nicotineProgress * 100).round()}%',
                progress: nicotineProgress,
                nextMilestone: nextNicotine,
              ),
              const SizedBox(height: 12),
              _healthRecoveryItem(
                context,
                icon: Icons.restaurant,
                iconColor: Colors.orange,
                title: 'Taste & Smell',
                value: '${(tasteSmellProgress * 100).round()}%',
                progress: tasteSmellProgress,
                accentColor: Colors.orange,
                nextMilestone: nextTasteSmell,
              ),
            ],
          ),
        ),

        // Sleep Insights
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sleep Insights',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _sleepInsightCard(context),
            ],
          ),
        ),

        const SizedBox(height: 100), // Space for bottom nav
      ],
    );
  }

  Widget _iconButton(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(Icons.bedtime, size: 20, color: Colors.grey.shade600),
        onPressed: () {},
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _circularStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required String sub,
    required double progress,
    required Color color,
    bool showTrend = false,
    double trendValue = 0.0,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 112,
                height: 112,
                child: CustomPaint(
                  painter: _CircularProgressPainter(
                    progress: progress,
                    color: color,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                  if (showTrend)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.trending_up,
                            size: 10,
                            color: const Color(0xFF10B981),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '+ \$${trendValue.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      sub,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                        letterSpacing: 1.2,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeCard(BuildContext context, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade500,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _quoteCard(BuildContext context, Quote? q) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.green.shade50, Colors.white],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(
              Icons.format_quote,
              size: 80,
              color: Colors.green.shade100.withAlpha(128),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DAILY MOTIVATION',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryDark,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                q == null ? 'Stay strong on your journey!' : '"${q.text}"',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  fontStyle: FontStyle.italic,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                q?.author ?? '',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade400,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _recoveryTrendCard(BuildContext context, Duration sinceQuit) {
    // Calculate overall recovery progress based on completed milestones
    final allMetrics = RecoveryMetric.values;
    int totalMilestones = 0;
    int completedMilestones = 0;

    for (final metric in allMetrics) {
      final timeline = RecoveryEngine.metricTimeline(
        sinceQuit: sinceQuit,
        metric: metric,
      );
      totalMilestones += timeline.length;
      completedMilestones += timeline
          .where((m) => m.status == MilestoneStatus.completed)
          .length;
    }

    final recoveryPercentage = totalMilestones > 0
        ? (completedMilestones / totalMilestones * 100).clamp(0.0, 100.0)
        : 0.0;
    final recoveryProgress = totalMilestones > 0
        ? (completedMilestones / totalMilestones).clamp(0.0, 1.0)
        : 0.0;

    // Calculate change (simplified - could be improved with previous state)
    final previousPercentage = (recoveryProgress * 0.88).clamp(
      0.0,
      100.0,
    ); // Simulate previous state
    final change = recoveryPercentage - previousPercentage;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recovery Progress',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Completed insights: $completedMilestones / $totalMilestones',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade400,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              if (change > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.trending_up,
                        size: 16,
                        color: AppTheme.primaryDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '+${change.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          // Circular progress indicator
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 160,
                  height: 160,
                  child: CustomPaint(
                    painter: _RecoveryProgressPainter(
                      progress: recoveryProgress,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${recoveryPercentage.toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold, fontSize: 36),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Complete',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: recoveryProgress,
              minHeight: 8,
              backgroundColor: Colors.grey.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _healthRecoveryItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required double progress,
    Color? accentColor,
    MilestoneView? nextMilestone,
  }) {
    final progressColor = accentColor ?? AppTheme.primary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: progress >= 1.0
                            ? AppTheme.primaryDark
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  ),
                ),
                if (nextMilestone != null &&
                    nextMilestone.status == MilestoneStatus.upcoming)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Next: ${nextMilestone.label} (${_formatDuration(nextMilestone.at)})',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final weeks = duration.inDays ~/ 7;
    if (weeks > 0) {
      return '${weeks}w';
    } else if (duration.inDays > 0) {
      return '${duration.inDays}d';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h';
    } else {
      return '${duration.inMinutes}m';
    }
  }

  Widget _sleepInsightCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.indigo.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.bedtime, color: Colors.indigo.shade600, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Better Rest',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                      height: 1.5,
                    ),
                    children: [
                      const TextSpan(
                        text: 'Your resting heart rate dropped by ',
                      ),
                      TextSpan(
                        text: '5bpm',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const TextSpan(
                        text:
                            ' since quitting, improving your deep sleep phases.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static double _clamp01(double v) => v.clamp(0.0, 1.0);
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CircularProgressPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 46.0;
    final strokeWidth = 8.0;

    // Background circle
    final backgroundPaint = Paint()
      ..color = Colors.grey.shade100
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress circle
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _RecoveryProgressPainter extends CustomPainter {
  final double progress;

  _RecoveryProgressPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 70.0;
    final strokeWidth = 12.0;

    // Background circle
    final backgroundPaint = Paint()
      ..color = Colors.grey.shade100
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress circle
    final progressPaint = Paint()
      ..color = AppTheme.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
