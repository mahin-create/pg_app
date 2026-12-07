import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/view/widgets/pg_card.dart';
import 'package:pg_app/shared/view/widgets/pg_map_view.dart';
import 'package:pg_app/features/auth/viewmodel/auth_bloc.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'package:pg_app/features/user/viewmodel/compare/compare_cubit.dart';
import 'package:pg_app/features/user/viewmodel/all_pgs/all_pgs_bloc.dart';
import 'package:pg_app/features/user/viewmodel/all_pgs/all_pgs_event.dart';
import 'package:pg_app/features/user/viewmodel/all_pgs/all_pgs_state.dart';

class AllPGsPage extends StatelessWidget {
  const AllPGsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final uid = authState is Authenticated ? authState.uid : '';

    return BlocProvider(
      create: (ctx) =>
          AllPGsBloc(ctx.read<PGRepository>())..add(AllPGsStarted(uid)),
      child: _AllPGsView(uid: uid),
    );
  }
}

class _AllPGsView extends StatefulWidget {
  final String uid;

  const _AllPGsView({required this.uid});

  @override
  State<_AllPGsView> createState() => _AllPGsViewState();
}

class _AllPGsViewState extends State<_AllPGsView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet() {
    final bloc = context.read<AllPGsBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return BlocBuilder<AllPGsBloc, AllPGsState>(
          bloc: bloc,
          builder: (context, s) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter & Sort PGs',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            bloc.add(AllPGsFiltersReset());
                            Navigator.pop(sheetCtx);
                          },
                          child: const Text('Reset All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Gender',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: ['All', ...AppConstants.pgGenders].map((g) {
                        return ChoiceChip(
                          label: Text(g),
                          selected: s.selectedGender == g,
                          onSelected: (_) => bloc.add(AllPGsGenderChanged(g)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Room Type',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: ['All', 'AC', 'Non-AC'].map((type) {
                        return ChoiceChip(
                          label: Text(type),
                          selected: s.acFilter == type,
                          onSelected: (_) => bloc.add(AllPGsAcChanged(type)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Food',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: ['All', 'With Food', 'Without Food'].map((f) {
                        return ChoiceChip(
                          label: Text(f),
                          selected: s.foodFilter == f,
                          onSelected: (_) => bloc.add(AllPGsFoodChanged(f)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Sharing Type',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: AppConstants.sharingOptions.map((option) {
                        return FilterChip(
                          label: Text(option),
                          selected: s.selectedSharing.contains(option),
                          onSelected: (_) =>
                              bloc.add(AllPGsSharingToggled(option)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Rent Range',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Rs. ${s.rentRange.start.round()} - Rs. ${s.rentRange.end.round()}',
                        ),
                      ],
                    ),
                    RangeSlider(
                      values: s.rentRange,
                      min: 2000,
                      max: 30000,
                      divisions: 28,
                      labels: RangeLabels(
                        '₹${s.rentRange.start.round()}',
                        '₹${s.rentRange.end.round()}',
                      ),
                      onChanged: (values) =>
                          bloc.add(AllPGsRentRangeChanged(values)),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Sort By',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: ['Newest', 'Rent Low', 'Rent High'].map((sort) {
                        return ChoiceChip(
                          label: Text(sort),
                          selected: s.sortBy == sort,
                          onSelected: (_) => bloc.add(AllPGsSortChanged(sort)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(sheetCtx),
                      child: const Text('Apply Filters'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AllPGsBloc, AllPGsState>(
      builder: (context, state) {
        final bloc = context.read<AllPGsBloc>();
        return Scaffold(
          appBar: AppBar(
            title: const Text('All PGs', overflow: TextOverflow.ellipsis),
            actions: [
              BlocBuilder<CompareCubit, List<PGModel>>(
                builder: (context, compareList) {
                  if (compareList.isEmpty) return const SizedBox.shrink();
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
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
                        child: Text(
                          'Compare (${compareList.length})',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      if (state.filteredPgs.length >= 2)
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () {
                            context.read<CompareCubit>().setItems(
                              state.filteredPgs,
                            );
                            context.push('/user/compare');
                          },
                          child: const Text(
                            'Compare All',
                            style: TextStyle(color: Colors.white),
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
              IconButton(
                icon: Icon(
                  state.showMap ? Icons.list_rounded : Icons.map_outlined,
                ),
                tooltip: state.showMap ? 'List View' : 'Map View',
                onPressed: () => bloc.add(AllPGsToggleMapRequested()),
              ),
              IconButton(
                icon: const Icon(Icons.tune),
                tooltip: 'Filters',
                onPressed: _openFilterSheet,
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search PG by name, area, or facility...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: state.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              bloc.add(AllPGsSearchChanged(''));
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) => bloc.add(AllPGsSearchChanged(value)),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.tune, size: 16),
                      label: const Text('All Filters'),
                      onPressed: _openFilterSheet,
                    ),
                    const SizedBox(width: 8),
                    ...AppConstants.pgGenders.map((g) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(g),
                          selected: state.selectedGender == g,
                          onSelected: (v) =>
                              bloc.add(AllPGsGenderChanged(v ? g : 'All')),
                        ),
                      );
                    }),
                    FilterChip(
                      label: const Text('AC'),
                      selected: state.acFilter == 'AC',
                      onSelected: (v) =>
                          bloc.add(AllPGsAcChanged(v ? 'AC' : 'All')),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('With Food'),
                      selected: state.foodFilter == 'With Food',
                      onSelected: (v) =>
                          bloc.add(AllPGsFoodChanged(v ? 'With Food' : 'All')),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: state.loading
                    ? const Center(child: CircularProgressIndicator())
                    : state.filteredPgs.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.search_off_rounded,
                                size: 58,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No PGs match your search or filters.',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: () {
                                  _searchController.clear();
                                  bloc.add(AllPGsFiltersReset());
                                },
                                child: const Text('Clear Filters'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : state.showMap
                    ? PGMapView(
                        pgs: state.filteredPgs,
                        onOpenDetails: (pg) => context.push(
                          '/user/pg-details/${pg.id}',
                          extra: pg,
                        ),
                      )
                    : BlocBuilder<CompareCubit, List<PGModel>>(
                        builder: (context, compareList) {
                          return ListView.builder(
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: state.filteredPgs.length,
                            itemBuilder: (context, index) {
                              final pg = state.filteredPgs[index];
                              final isFav = state.favouritePgIds.contains(
                                pg.id,
                              );
                              final inCompare = compareList.any(
                                (c) => c.id == pg.id,
                              );
                              return PGCard(
                                pg: pg,
                                isFavourite: isFav,
                                onFavouriteToggle: widget.uid.isEmpty
                                    ? null
                                    : () => bloc.add(
                                        AllPGsToggleFavouriteRequested(
                                          uid: widget.uid,
                                          pgId: pg.id,
                                        ),
                                      ),
                                isSelectedForCompare: inCompare,
                                onCompareToggle: () => context
                                    .read<CompareCubit>()
                                    .toggle(pg),
                                onTap: () => context.push(
                                  '/user/pg-details/${pg.id}',
                                  extra: pg,
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
