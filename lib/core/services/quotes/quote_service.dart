import '../../constants/app_constants.dart';

class DailyQuote {
  final String quote;
  final String author;

  const DailyQuote({required this.quote, required this.author});

  String get formatted => '"$quote" — $author';
}

class QuoteService {
  QuoteService._();

  static DailyQuote getDailyQuote([DateTime? date]) {
    final now = date ?? DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    final dayOfYear = now.difference(startOfYear).inDays;
    final quotes = AppConstants.motivationalQuotes;
    final index = (dayOfYear + now.year) % quotes.length;
    final item = quotes[index];
    return DailyQuote(
      quote: item['quote'] ?? 'Stay focused and keep moving forward.',
      author: item['author'] ?? 'PG App',
    );
  }
}
