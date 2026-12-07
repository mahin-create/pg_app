import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/notifications/notification_service.dart';

class NotificationsCubit extends Cubit<List<AppNotificationItem>> {
  NotificationsCubit() : super(NotificationService.instance.inbox.value) {
    NotificationService.instance.inbox.addListener(_onChanged);
    NotificationService.instance.markAllAsRead();
  }

  void _onChanged() {
    emit(NotificationService.instance.inbox.value);
  }

  Future<void> triggerDailyQuotePreview() async {
    await NotificationService.instance.showDailyQuoteNow();
    NotificationService.instance.markAllAsRead();
  }

  @override
  Future<void> close() {
    NotificationService.instance.markAllAsRead();
    NotificationService.instance.inbox.removeListener(_onChanged);
    return super.close();
  }
}
