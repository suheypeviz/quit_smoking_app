import '../../core/constants/asset_paths.dart';
import '../local/asset_loader.dart';
import '../../domain/models/health_insight.dart';
import '../../domain/models/insight_category.dart';

class InsightsRepository {
  final AssetLoader loader;
  InsightsRepository(this.loader);

  Future<List<HealthInsight>> getInsights() async {
    final json = await loader.loadJson(AssetPaths.insights);
    final list = (json["insights"] as List<dynamic>? ?? const []);
    return list.map((e) => HealthInsight.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<InsightCategory>> getCategories() async {
    final json = await loader.loadJson(AssetPaths.insights);
    final list = (json["categories"] as List<dynamic>? ?? const []);
    return list.map((e) => InsightCategory.fromJson(e as Map<String, dynamic>)).toList();
  }
}
