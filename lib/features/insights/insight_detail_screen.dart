import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/models/health_insight.dart';
import '../../domain/models/milestone_status.dart';
import '../../domain/models/insight_category.dart';
import '../../core/recovery/recovery_engine.dart';
import '../../core/utils/icon_mapper.dart';
import '../../data/local/local_store.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/insights_repository.dart';
import '../../data/local/asset_loader.dart';
import '../../app/theme.dart';

class InsightDetailScreen extends StatefulWidget {
  final HealthInsight insight;
  const InsightDetailScreen({super.key, required this.insight});

  @override
  State<InsightDetailScreen> createState() => _InsightDetailScreenState();
}

class _InsightDetailScreenState extends State<InsightDetailScreen> {
  bool _expanded = false;
  String _selectedTimeframe = '7 Days';
  DateTime? _quitDateTime;
  List<InsightCategory>? _categories;

  @override
  void initState() {
    super.initState();
    _loadQuitDate();
    _loadCategories();
  }

  Future<void> _loadQuitDate() async {
    final userRepo = UserRepository(LocalStore());
    final profile = await userRepo.loadProfile();
    if (mounted) {
      setState(() {
        _quitDateTime = profile.quitDateTime;
      });
    }
  }

  Future<void> _loadCategories() async {
    final repo = InsightsRepository(AssetLoader());
    final categories = await repo.getCategories();
    if (mounted) {
      setState(() {
        _categories = categories;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final insight = widget.insight;
    final sinceQuit = (_quitDateTime == null)
        ? Duration.zero
        : DateTime.now().difference(_quitDateTime!);

    // Build timeline with status using RecoveryEngine
    final timelineViews = RecoveryEngine.fromDurations(
      sinceQuit: sinceQuit,
      milestones: insight.timeline
          .map((t) => (t.toDuration(), t.label))
          .toList(),
    );
    
    // Get category icon and label using IconMapper
    IconData categoryIcon = Icons.insights;
    String categoryLabel = 'Recovery';
    if (insight.categoryIds.isNotEmpty && _categories != null) {
      final category = _categories!.firstWhere(
        (c) => c.id == insight.categoryIds.first,
        orElse: () => InsightCategory(id: '', label: 'Recovery', iconKey: 'grid_view'),
      );
      categoryIcon = IconMapper.fromKey(category.iconKey, fallback: Icons.insights);
      categoryLabel = category.label;
      // Add "Recovery" suffix for certain categories
      if (category.id == 'sleep') {
        categoryLabel = 'Sleep Recovery';
      } else if (category.id == 'lungs') {
        categoryLabel = 'Lung Health';
      } else if (category.id == 'heart') {
        categoryLabel = 'Heart Health';
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF111814)),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        IconButton(
                          icon: const Icon(Icons.ios_share, color: Color(0xFF111814)),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),

                  // Hero Image
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppTheme.primary.withOpacity(0.8),
                            AppTheme.primaryDark,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Gradient overlay
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.3),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          // Category badge
                          Positioned(
                            bottom: 16,
                            left: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(categoryIcon, size: 18, color: AppTheme.primaryDark),
                                  const SizedBox(width: 6),
                                  Text(
                                    categoryLabel.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryDark,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Title and Subtitle
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          insight.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 28,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          insight.subtitle,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                              ),
                        ),
                      ],
                    ),
                  ),

                  // Stats Card with Chart
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.trending_up, color: AppTheme.primaryDark, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'AVG. DEEP SLEEP',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade600,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '1h 45m',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 36,
                                    ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '+15%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '+45m vs last month',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: 0.75,
                              minHeight: 6,
                              backgroundColor: Colors.grey.shade100,
                              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Oxygen Saturation Chart
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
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
                              Text(
                                'Oxygen Saturation',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: DropdownButton<String>(
                                  value: _selectedTimeframe,
                                  underline: const SizedBox(),
                                  isDense: true,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                  items: ['7 Days', '1 Month', '3 Months']
                                      .map((item) => DropdownMenuItem(
                                            value: item,
                                            child: Text(item),
                                          ))
                                      .toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _selectedTimeframe = value);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 192,
                            child: CustomPaint(
                              painter: _OxygenChartPainter(),
                              child: Container(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade100),
                            ),
                            child: Center(
                              child: RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                  children: [
                                    const TextSpan(text: 'Your blood oxygen levels normalized within '),
                                    TextSpan(
                                      text: '12 hours',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryDark,
                                      ),
                                    ),
                                    const TextSpan(text: '.'),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // The Science
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'The Science',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                        ),
                        const SizedBox(height: 12),
                        ...insight.science.map((p) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                p,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: Colors.grey.shade700,
                                      height: 1.6,
                                      fontSize: 16,
                                    ),
                              ),
                            )),
                      ],
                    ),
                  ),

                  // Expandable Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => setState(() => _expanded = !_expanded),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'What this means for you',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Icon(
                                      _expanded ? Icons.expand_less : Icons.expand_more,
                                      color: Colors.grey.shade400,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (_expanded)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                                border: Border(
                                  top: BorderSide(color: Colors.grey.shade200),
                                ),
                              ),
                              child: Text(
                                'With CO eliminated from your system, your oxygen saturation levels return to 95-100%. This allows your brain to cycle through REM sleep more efficiently, leading to vivid dreams and feeling more rested upon waking.',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey.shade700,
                                      height: 1.6,
                                      fontSize: 14,
                                    ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Recovery Timeline
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RECOVERY TIMELINE',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...timelineViews.asMap().entries.map((entry) {
                          final index = entry.key;
                          final milestone = entry.value;
                          final isCompleted = milestone.status == MilestoneStatus.completed;
                          final isCurrent = milestone.status == MilestoneStatus.current;
                          final isUpcoming = milestone.status == MilestoneStatus.upcoming;

                          String timeLabel = '';
                          final weeks = milestone.at.inDays ~/ 7;
                          if (weeks > 0) {
                            timeLabel = '$weeks Weeks';
                          } else if (milestone.at.inDays > 0) {
                            timeLabel = '${milestone.at.inDays} Days';
                          } else if (milestone.at.inHours > 0) {
                            timeLabel = '${milestone.at.inHours} Hours';
                          } else {
                            timeLabel = '${milestone.at.inMinutes} Minutes';
                          }

                          return Padding(
                            padding: EdgeInsets.only(bottom: index < timelineViews.length - 1 ? 24 : 0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: isCompleted
                                            ? AppTheme.primary
                                            : isCurrent
                                                ? AppTheme.primaryDark
                                                : Colors.grey.shade300,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 4),
                                        boxShadow: (isCompleted || isCurrent)
                                            ? [
                                                BoxShadow(
                                                  color: AppTheme.primary.withOpacity(0.3),
                                                  blurRadius: 4,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ]
                                            : null,
                                      ),
                                    ),
                                    if (index < insight.timeline.length - 1)
                                      Container(
                                        width: 2,
                                        height: 24,
                                        color: Colors.grey.shade200,
                                        margin: const EdgeInsets.only(top: 4),
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        timeLabel,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: isCompleted
                                              ? AppTheme.primaryDark
                                              : isCurrent
                                                  ? AppTheme.primaryDark
                                                  : Colors.grey.shade900,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        milestone.label,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      if (isCompleted)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4, left: 4),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Text('✅ ', style: TextStyle(fontSize: 14)),
                                              Text(
                                                'Completed',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: AppTheme.primary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      else if (isCurrent)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4, left: 4),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Text('⏳ ', style: TextStyle(fontSize: 14)),
                                              Text(
                                                'Current',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: AppTheme.primaryDark,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      else if (isUpcoming)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4, left: 4),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Text('🔒 ', style: TextStyle(fontSize: 14)),
                                              Text(
                                                'Upcoming',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade600,
                                                  fontWeight: FontWeight.w600,
                                                ),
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
                        }),
                      ],
                    ),
                  ),

                  // Evidence & Sources
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Evidence & Sources',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                        ),
                        const SizedBox(height: 12),
                        ...insight.evidenceLinks.map((link) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () async {
                                  final uri = Uri.parse(link.url);
                                  if (await canLaunchUrl(uri)) {
                                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                                  }
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.grey.shade200),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: Colors.blue.shade50,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.medical_services,
                                          color: Colors.blue.shade600,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              link.title,
                                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              link.publisher,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.open_in_new,
                                        color: Colors.grey.shade400,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100), // Space for bottom button
                ],
              ),
            ),

            // Bottom Action Button
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.backgroundLight.withOpacity(0.0),
                      AppTheme.backgroundLight,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade900,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {},
                        borderRadius: BorderRadius.circular(12),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.edit_note, color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Log Journal Entry',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OxygenChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Draw grid lines
    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    for (int i = 0; i < 3; i++) {
      final y = size.height * (i / 2);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // Sample data points (showing improvement over time)
    final points = [
      Offset(size.width * 0.0, size.height * 0.9),
      Offset(size.width * 0.5, size.height * 0.3),
      Offset(size.width * 1.0, size.height * 0.1),
    ];

    // Draw gradient fill
    final path = Path();
    path.moveTo(points.first.dx, size.height);
    path.lineTo(points[0].dx, points[0].dy);
    path.cubicTo(
      points[0].dx + (points[1].dx - points[0].dx) / 3,
      points[0].dy + (points[1].dy - points[0].dy) / 3,
      points[1].dx - (points[1].dx - points[0].dx) / 3,
      points[1].dy - (points[1].dy - points[0].dy) / 3,
      points[1].dx,
      points[1].dy,
    );
    path.cubicTo(
      points[1].dx + (points[2].dx - points[1].dx) / 3,
      points[1].dy + (points[2].dy - points[1].dy) / 3,
      points[2].dx - (points[2].dx - points[1].dx) / 3,
      points[2].dy - (points[2].dy - points[1].dy) / 3,
      points[2].dx,
      points[2].dy,
    );
    path.lineTo(points.last.dx, size.height);
    path.close();

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppTheme.primary.withOpacity(0.3),
          AppTheme.primary.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path, gradientPaint);

    // Draw line
    final linePaint = Paint()
      ..color = AppTheme.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final linePath = Path();
    linePath.moveTo(points[0].dx, points[0].dy);
    linePath.cubicTo(
      points[0].dx + (points[1].dx - points[0].dx) / 3,
      points[0].dy + (points[1].dy - points[0].dy) / 3,
      points[1].dx - (points[1].dx - points[0].dx) / 3,
      points[1].dy - (points[1].dy - points[0].dy) / 3,
      points[1].dx,
      points[1].dy,
    );
    linePath.cubicTo(
      points[1].dx + (points[2].dx - points[1].dx) / 3,
      points[1].dy + (points[2].dy - points[1].dy) / 3,
      points[2].dx - (points[2].dx - points[1].dx) / 3,
      points[2].dy - (points[2].dy - points[1].dy) / 3,
      points[2].dx,
      points[2].dy,
    );
    canvas.drawPath(linePath, linePaint);

    // Draw points
    final pointPaint = Paint()
      ..color = AppTheme.primary
      ..style = PaintingStyle.fill;
    final pointBorderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (final point in points) {
      canvas.drawCircle(point, 2, pointBorderPaint);
      canvas.drawCircle(point, 1, pointPaint);
    }

    // Draw labels
    final textStyle = TextStyle(
      fontSize: 12,
      color: Colors.grey.shade400,
      fontWeight: FontWeight.w500,
    );
    final textPainter = TextPainter(
      text: TextSpan(text: 'Day 1', style: textStyle),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(0, size.height + 8));

    textPainter.text = TextSpan(text: 'Day 14', style: textStyle);
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width * 0.5 - textPainter.width / 2, size.height + 8));

    textPainter.text = TextSpan(text: 'Day 30', style: textStyle);
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width - textPainter.width, size.height + 8));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
