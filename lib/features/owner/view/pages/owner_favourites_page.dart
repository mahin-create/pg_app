import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pg_app/features/auth/viewmodel/auth_bloc.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'package:pg_app/features/owner/viewmodel/dashboard/owner_dashboard_bloc.dart';
import 'package:pg_app/features/owner/viewmodel/dashboard/owner_dashboard_event.dart';
import 'package:pg_app/features/owner/viewmodel/dashboard/owner_dashboard_state.dart';

class OwnerFavouritesPage extends StatelessWidget {
  const OwnerFavouritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final uid = authState is Authenticated ? authState.uid : '';

    return BlocProvider(
      create: (ctx) =>
          OwnerDashboardBloc(ctx.read<PGRepository>())
            ..add(OwnerDashboardStarted(uid)),
      child: Scaffold(
        appBar: AppBar(title: const Text('Favourite Count')),
        body: uid.isEmpty
            ? const Center(child: Text('Sign in to view favourite counts.'))
            : BlocBuilder<OwnerDashboardBloc, OwnerDashboardState>(
                builder: (context, state) {
                  if (state.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final pgs = state.pgs;
                  final totalFavs = state.totalFavourites;

                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.favorite_rounded,
                                size: 48,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '$totalFavs',
                                style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Total Users Who Favourited Your PGs',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primaryContainer.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.privacy_tip_outlined, size: 22),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Privacy Protected: Only the count is shown. Users\' names, contacts, and personal details are never shared with PG owners.',
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (pgs.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text('No PGs listed yet.'),
                          ),
                        )
                      else
                        ...pgs.map(
                          (pg) => Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.apartment),
                              ),
                              title: Text(
                                pg.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(pg.areaOrAddress),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.favorite,
                                      color: Colors.red,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${pg.favouriteCount}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
