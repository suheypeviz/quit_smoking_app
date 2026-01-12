import 'dart:async';
import 'dart:convert';
import 'dart:math';
import '../database/database_service.dart';
import '../../domain/models/health_insight.dart';
import '../../domain/models/insight_category.dart';

class InsightsRepository {
  final DatabaseService _db;
  InsightsRepository(this._db);

  Future<List<HealthInsight>> getInsights() async {
    try {
      final data = await _db.getHealthInsights().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('Timeout getting health insights from database');
          return <Map<String, dynamic>>[];
        },
      );
      if (data.isEmpty) {
        print('Warning: No health insights found in database');
        return [];
      }

      final insights = <HealthInsight>[];
      for (final json in data) {
        try {
          // Postgres might return JSONB as String or Object depending on driver/type text
          // We ensure timeline and evidenceLinks are Lists
          var timeline = json['timeline'];
          if (timeline is String) {
            timeline = jsonDecode(timeline);
          } else {
            timeline ??= [];
          }

          var evidenceLinks = json['evidenceLinks'];
          if (evidenceLinks is String) {
            evidenceLinks = jsonDecode(evidenceLinks);
          } else {
            evidenceLinks ??= [];
          }

          // Handle array columns that might act similarly
          var categoryIds = json['categoryIds'];
          if (categoryIds == null) {
            categoryIds = [];
          } else if (categoryIds is String) {
            // This can happen if it didn't parse array properly
            // But usually it returns List<dynamic>
            try {
              categoryIds = jsonDecode(categoryIds);
            } catch (e) {
              categoryIds = [];
            }
          }

          final modJson = Map<String, dynamic>.from(json);
          modJson['timeline'] = timeline ?? [];
          modJson['evidenceLinks'] = evidenceLinks ?? [];
          modJson['categoryIds'] = categoryIds ?? [];

          insights.add(HealthInsight.fromJson(modJson));
        } catch (e, stackTrace) {
          print('Error parsing health insight (skipping): $e');
          print('Stack trace: $stackTrace');
          print('JSON data: $json');
          // Skip invalid items instead of failing the entire operation
          continue;
        }
      }
      return insights;
    } catch (e) {
      print('Error in getInsights: $e');
      return [];
    }
  }

  Future<List<InsightCategory>> getCategories() async {
    try {
      final data = await _db.getInsightCategories().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('Timeout getting categories from database');
          return <Map<String, dynamic>>[];
        },
      );
      if (data.isEmpty) {
        print('Warning: No categories found in database');
        return [];
      }
      return data.map((json) => InsightCategory.fromJson(json)).toList();
    } catch (e) {
      print('Error in getCategories: $e');
      return [];
    }
  }

  /// Get a random featured insight for the day (same insight per day)
  Future<HealthInsight?> getFeaturedInsight(DateTime date) async {
    final insights = await getInsights();
    if (insights.isEmpty) return null;

    // Use date as seed for random selection (same insight per day)
    final days =
        date.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    final random = Random(days);
    return insights[random.nextInt(insights.length)];
  }
}
