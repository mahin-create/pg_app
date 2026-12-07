import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/services/notifications/notification_service.dart';
import 'package:pg_app/features/auth/viewmodel/auth_bloc.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';
import '../../viewmodel/notifications_cubit.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Notifications'),
              actions: [
                TextButton.icon(
                  onPressed: () async {
                    await context
                        .read<NotificationsCubit>()
                        .triggerDailyQuotePreview();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Daily Motivational Quote notification sent!',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: const Text(
                    'Test Quote',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            body: BlocBuilder<NotificationsCubit, List<AppNotificationItem>>(
              builder: (context, items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.notifications_none_rounded,
                            size: 64,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No notifications yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'You will receive alerts here when a new PG is added or when the daily 8:00 AM quote triggers.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: () => context
                                .read<NotificationsCubit>()
                                .triggerDailyQuotePreview(),
                            icon: const Icon(
                              Icons.notifications_active_outlined,
                            ),
                            label: const Text(
                              'Send Daily Quote Notification Now',
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final hasPg = item.pgId != null && item.pgId!.isNotEmpty;
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.14),
                          child: Icon(
                            hasPg
                                ? Icons.apartment
                                : Icons.format_quote_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(item.body),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat(
                                'dd MMM, hh:mm a',
                              ).format(item.timestamp),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          if (hasPg) {
                            context.push('/user/pg-details/${item.pgId}');
                          } else {
                            final auth = context.read<AuthBloc>().state;
                            if (auth is Authenticated) {
                              context.go(AppRouter.homeForRole(auth.role));
                            } else {
                              context.go('/');
                            }
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
