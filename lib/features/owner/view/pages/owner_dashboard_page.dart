import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/notifications/notification_service.dart';
import '../../../../core/services/widget/home_widget_service.dart';
import 'package:pg_app/shared/viewmodel/theme_cubit.dart';
import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/view/widgets/daily_quote_card.dart';
import 'package:pg_app/shared/view/widgets/loading_overlay.dart';
import 'package:pg_app/shared/view/widgets/pg_image.dart';
import 'package:pg_app/features/auth/viewmodel/auth_bloc.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'package:pg_app/features/owner/viewmodel/dashboard/owner_dashboard_bloc.dart';
import 'package:pg_app/features/owner/viewmodel/dashboard/owner_dashboard_event.dart';
import 'package:pg_app/features/owner/viewmodel/dashboard/owner_dashboard_state.dart';

class OwnerDashboardPage extends StatefulWidget {
  const OwnerDashboardPage({super.key});

  @override
  State<OwnerDashboardPage> createState() => _OwnerDashboardPageState();
}

class _OwnerDashboardPageState extends State<OwnerDashboardPage> {
  @override
  void initState() {
    super.initState();
    HomeWidgetService.syncWidget();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final uid = authState is Authenticated ? authState.uid : '';
    final themeCubit = context.watch<ThemeCubit>();

    return BlocProvider(
      create: (ctx) =>
          OwnerDashboardBloc(ctx.read<PGRepository>())
            ..add(OwnerDashboardStarted(uid)),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Owner Dashboard'),
          actions: [
            IconButton(
              icon: Icon(
                themeCubit.isDark
                    ? Icons.light_mode
                    : Icons.dark_mode_outlined,
              ),
              tooltip: 'Toggle Theme',
              onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/owner/add-pg'),
          icon: const Icon(Icons.add),
          label: const Text('Add New PG'),
        ),
        body: uid.isEmpty
            ? const Center(child: Text('Sign in to view your PGs.'))
            : BlocConsumer<OwnerDashboardBloc, OwnerDashboardState>(
                listener: (context, state) {
                  if (state.feedbackMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.feedbackMessage!)),
                    );
                  }
                },
                builder: (context, state) {
                  if (state.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final pgs = state.pgs;
                  return LoadingOverlay(
                    isLoading: state.deleting,
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 92),
                      children: [
                        DailyQuoteCard(
                          onNotifyTap: () async {
                            await NotificationService.instance
                                .showDailyQuoteNow();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Daily quote notification shown!',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                          child: Text(
                            'Your Listed PGs (${pgs.length})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (pgs.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.apartment_outlined,
                                      size: 56,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No PG listed yet',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Add your PG hostel details using the + Add New PG button below so students and working professionals can discover it.',
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        else
                          ...pgs.map((pg) => _OwnerPGCard(pg: pg)),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _OwnerPGCard extends StatelessWidget {
  final PGModel pg;

  const _OwnerPGCard({required this.pg});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pg.photos.isNotEmpty)
            SizedBox(
              height: 175,
              child: PageView.builder(
                itemCount: pg.photos.length,
                itemBuilder: (_, idx) => PGImage(
                  source: pg.photos[idx],
                  height: 175,
                  width: double.infinity,
                ),
              ),
            )
          else
            Container(
              height: 140,
              width: double.infinity,
              color: theme.colorScheme.surfaceContainerHighest,
              child: Icon(
                Icons.apartment_rounded,
                size: 56,
                color: theme.colorScheme.primary,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        pg.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Chip(
                      avatar: const Icon(
                        Icons.favorite,
                        color: Colors.red,
                        size: 16,
                      ),
                      label: Text('${pg.favouriteCount}'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${pg.rentRangeLabel} / month',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(child: Text(pg.address)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(pg.contactPhone),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Chip(label: Text(pg.gender)),
                    Chip(label: Text(pg.ac ? 'AC' : 'Non-AC')),
                    Chip(label: Text(pg.food ? 'With Food' : 'Without Food')),
                    ...pg.sharing.map((s) => Chip(label: Text(s))),
                    ...pg.features.map((f) => Chip(label: Text(f))),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.push(
                          '/owner/edit-pg/${pg.id}',
                          extra: pg,
                        ),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit PG'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmDelete(context, pg),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Delete PG'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          minimumSize: const Size(double.infinity, 50),
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, PGModel pg) async {
    final bloc = context.read<OwnerDashboardBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete PG'),
        content: Text('Are you sure you want to delete "${pg.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      bloc.add(OwnerDashboardDeletePGRequested(pg.id));
    }
  }
}
