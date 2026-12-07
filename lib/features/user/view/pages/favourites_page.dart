import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/view/widgets/pg_card.dart';
import 'package:pg_app/features/auth/viewmodel/auth_bloc.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'package:pg_app/features/user/viewmodel/compare/compare_cubit.dart';
import 'package:pg_app/features/user/viewmodel/favourites/favourites_bloc.dart';
import 'package:pg_app/features/user/viewmodel/favourites/favourites_event.dart';
import 'package:pg_app/features/user/viewmodel/favourites/favourites_state.dart';

class FavouritesPage extends StatelessWidget {
  const FavouritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final uid = authState is Authenticated ? authState.uid : '';

    return BlocProvider(
      create: (ctx) =>
          FavouritesBloc(ctx.read<PGRepository>())..add(FavouritesStarted(uid)),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Favourites'),
          actions: [
            BlocBuilder<CompareCubit, List<PGModel>>(
              builder: (context, compareList) {
                if (compareList.isEmpty) return const SizedBox.shrink();
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        if (compareList.length >= 2) {
                          context.push('/user/compare');
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Select at least 2 PGs to compare side by side.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.compare_arrows,
                        color: Colors.white,
                      ),
                      label: Text(
                        'Compare (${compareList.length})',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      tooltip: 'Cancel Compare',
                      onPressed: () => context.read<CompareCubit>().clear(),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        body: uid.isEmpty
            ? const Center(child: Text('Sign in to view favourites.'))
            : BlocBuilder<FavouritesBloc, FavouritesState>(
                builder: (context, state) {
                  if (state.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final favPgs = state.favouritePgs;
                  if (favPgs.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.favorite_border,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No favourite PGs yet',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Tap the heart icon on any PG to save it here and compare side by side.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => context.go('/user/all-pgs'),
                              child: const Text('Explore All PGs'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return BlocBuilder<CompareCubit, List<PGModel>>(
                    builder: (context, compareList) {
                      return Column(
                        children: [
                          if (favPgs.length >= 2 || compareList.isNotEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer
                                  .withValues(alpha: 0.4),
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.compare_arrows, size: 20),
                                      SizedBox(width: 6),
                                      Text(
                                        'Compare PGs',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Wrap(
                                    spacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (compareList.isNotEmpty)
                                        FilledButton.tonal(
                                          onPressed: () {
                                            if (compareList.length >= 2) {
                                              context.push('/user/compare');
                                            } else {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Select at least 2 PGs to compare side by side.',
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                          child: Text(
                                            'Compare (${compareList.length})',
                                          ),
                                        ),
                                      if (favPgs.length >= 2)
                                        TextButton(
                                          onPressed: () {
                                            context
                                                .read<CompareCubit>()
                                                .setItems(favPgs);
                                            context.push('/user/compare');
                                          },
                                          child: const Text('Compare All'),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.only(bottom: 84),
                              itemCount: favPgs.length,
                              itemBuilder: (context, index) {
                                final pg = favPgs[index];
                                final inCompare = compareList.any(
                                  (c) => c.id == pg.id,
                                );
                                return PGCard(
                                  pg: pg,
                                  isFavourite: true,
                                  onFavouriteToggle: () =>
                                      context.read<FavouritesBloc>().add(
                                        FavouritesRemoveRequested(
                                          uid: uid,
                                          pgId: pg.id,
                                        ),
                                      ),
                                  isSelectedForCompare: inCompare,
                                  onCompareToggle: () =>
                                      context.read<CompareCubit>().toggle(pg),
                                  onTap: () => context.push(
                                    '/user/pg-details/${pg.id}',
                                    extra: pg,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}
