import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:pg_app/shared/model/pg_model.dart';
import '../../constants/app_constants.dart';
import '../quotes/quote_service.dart';

class HomeWidgetService {
  HomeWidgetService._();

  static Future<void> syncWidget({PGModel? latestPg}) async {
    if (kIsWeb) return;
    try {
      final daily = QuoteService.getDailyQuote();
      await HomeWidget.saveWidgetData<String>('quote_text', '"${daily.quote}"');
      await HomeWidget.saveWidgetData<String>('quote_author', '- ${daily.author}');

      if (latestPg != null) {
        await HomeWidget.saveWidgetData<String>(
          'latest_pg_title',
          'Latest PG: ${latestPg.name}',
        );
        await HomeWidget.saveWidgetData<String>(
          'latest_pg_subtitle',
          '${latestPg.areaOrAddress} • ${latestPg.rentRangeLabel}',
        );
      }

      await HomeWidget.updateWidget(
        androidName: AppConstants.androidWidgetName,
        iOSName: AppConstants.iOSWidgetName,
      );
    } catch (e) {
      debugPrint('HomeWidget sync skipped/failed: $e');
    }
  }
}
