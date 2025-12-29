import 'dart:math';
import '../database/database_service.dart';
import '../../domain/models/quote.dart';

class QuotesRepository {
  final DatabaseService _db;
  QuotesRepository(this._db);

  Future<List<Quote>> getQuotes() async {
    final data = await _db.getQuotes();
    return data.map((e) => Quote.fromJson(e)).toList();
  }

  Future<Quote?> getQuoteOfTheDay(DateTime date) async {
    final quotes = await getQuotes();
    if (quotes.isEmpty) return null;
    
    // Use date as seed for random selection (same quote per day)
    final days = date.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    final random = Random(days);
    return quotes[random.nextInt(quotes.length)];
  }
}
