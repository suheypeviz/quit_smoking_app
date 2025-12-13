import '../../core/constants/asset_paths.dart';
import '../local/asset_loader.dart';
import '../../domain/models/health_insight.dart';

class InsightsRepository {
  final AssetLoader loader;
  InsightsRepository(this.loader);

  Future<List<HealthInsight>> getInsights() async {
    final json = await loader.loadJson(AssetPaths.insights);
    final list = (json["insights"] as List<dynamic>? ?? const []);
    return list.map((e) => HealthInsight.fromJson(e as Map<String, dynamic>)).toList();
  }
}
