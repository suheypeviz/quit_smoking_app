import 'dart:convert';
import 'dart:math';
import '../database/database_service.dart';
import '../../domain/models/health_insight.dart';
import '../../domain/models/insight_category.dart';

class InsightsRepository {
  final DatabaseService _db;
  InsightsRepository(this._db);

  Future<List<HealthInsight>> getInsights() async {
    final data = await _db.getHealthInsights();
    return data.map((json) {
      // Postgres might return JSONB as String or Object depending on driver/type text
      // We ensure timeline and evidenceLinks are Lists
      var timeline = json['timeline'];
      if (timeline is String) {
        timeline = jsonDecode(timeline);
      }
      
      var evidenceLinks = json['evidenceLinks'];
      if (evidenceLinks is String) {
        evidenceLinks = jsonDecode(evidenceLinks);
      }
      
      // Handle array columns that might act similarly
      var categoryIds = json['categoryIds'];
      if (categoryIds is String) {
         // This can happen if it didn't parse array properly
         // But usually it returns List<dynamic>
      }

      final modJson = Map<String, dynamic>.from(json);
      modJson['timeline'] = timeline;
      modJson['evidenceLinks'] = evidenceLinks;

      return HealthInsight.fromJson(modJson);
    }).toList();
  }

  Future<List<InsightCategory>> getCategories() async {
    final data = await _db.getInsightCategories();
    return data.map((json) => InsightCategory.fromJson(json)).toList();
  }

  /// Get a random featured insight for the day (same insight per day)
  Future<HealthInsight?> getFeaturedInsight(DateTime date) async {
    final insights = await getInsights();
    if (insights.isEmpty) return null;
    
    // Use date as seed for random selection (same insight per day)
    final days = date.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    final random = Random(days);
    return insights[random.nextInt(insights.length)];
  }
}
