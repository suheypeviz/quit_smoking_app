import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/insights_repository.dart';
import '../../domain/models/health_insight.dart';
import '../../domain/models/insight_category.dart';
import 'user_profile_provider.dart';

final insightsRepositoryProvider = Provider<InsightsRepository>((ref) {
  return InsightsRepository(ref.watch(databaseServiceProvider));
});

final insightsProvider = FutureProvider<List<HealthInsight>>((ref) async {
  final repo = ref.read(insightsRepositoryProvider);
  return await repo.getInsights();
});

final categoriesProvider = FutureProvider<List<InsightCategory>>((ref) async {
  final repo = ref.read(insightsRepositoryProvider);
  return await repo.getCategories();
});

final selectedCategoryProvider = StateProvider<String>((ref) => "all");

final featuredInsightProvider = FutureProvider<HealthInsight?>((ref) async {
  final repo = ref.read(insightsRepositoryProvider);
  final now = DateTime.now();
  // Normalize to wait for midnight or just pass now if repo handles normalization,
  // but to be safe and consistent with previous logic, we keep using the date.
  // Ideally, use a normalized date (midnight) to ensure stability throughout the day.
  return await repo.getFeaturedInsight(now);
});
