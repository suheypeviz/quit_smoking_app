import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/asset_loader.dart';
import '../data/repositories/quotes_repository.dart';
import '../domain/models/quote.dart';

final quotesRepositoryProvider = Provider<QuotesRepository>((ref) {
  return QuotesRepository(AssetLoader());
});

final quoteOfTheDayProvider = FutureProvider.family<Quote?, DateTime>((ref, date) async {
  final repo = ref.read(quotesRepositoryProvider);
  return await repo.getQuoteOfTheDay(date);
});

