import '../../core/constants/asset_paths.dart';
import '../../data/local/asset_loader.dart';
import '../../domain/models/quote.dart';

class QuotesRepository {
  final AssetLoader loader;
  QuotesRepository(this.loader);

  Future<List<Quote>> getQuotes() async {
    final json = await loader.loadJson(AssetPaths.quotes);
    final list = (json["quotes"] as List<dynamic>? ?? const []);
    return list.map((e) => Quote.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Quote?> getQuoteOfTheDay(DateTime date) async {
    final quotes = await getQuotes();
    if (quotes.isEmpty) return null;
    final days = date.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    return quotes[days % quotes.length];
  }
}
