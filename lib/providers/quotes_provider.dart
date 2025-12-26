import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/quotes_repository.dart';
import 'user_profile_provider.dart';
import '../domain/models/quote.dart';

final quotesRepositoryProvider = Provider<QuotesRepository>((ref) {
  return QuotesRepository(ref.watch(databaseServiceProvider));
});

final quoteOfTheDayProvider = FutureProvider.family<Quote?, DateTime>((ref, date) async {
  final repo = ref.read(quotesRepositoryProvider);
  return await repo.getQuoteOfTheDay(date);
});

