import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pg_app/core/constants/app_constants.dart';
import 'package:pg_app/core/services/location/location_service.dart';
import 'package:pg_app/core/services/notifications/notification_service.dart';
import '../../../../core/services/widget/home_widget_service.dart';
import 'package:pg_app/shared/viewmodel/theme_cubit.dart';
import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/view/widgets/daily_quote_card.dart';
import 'package:pg_app/shared/view/widgets/map_location_picker.dart';
import 'package:pg_app/shared/view/widgets/pg_card.dart';
import 'package:pg_app/shared/view/widgets/pg_map_view.dart';
import 'package:pg_app/features/auth/viewmodel/auth_bloc.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'package:pg_app/features/user/viewmodel/compare/compare_cubit.dart';
import 'package:pg_app/features/user/viewmodel/home/user_home_bloc.dart';
import 'package:pg_app/features/user/viewmodel/home/user_home_event.dart';
import 'package:pg_app/features/user/viewmodel/home/user_home_state.dart';

class UserHomePage extends StatelessWidget {
  const UserHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final uid = authState is Authenticated ? authState.uid : '';

    return BlocProvider(
      create: (ctx) =>
          UserHomeBloc(ctx.read<PGRepository>())..add(UserHomeStarted(uid)),
      child: _UserHomeView(uid: uid),
    );
  }
}

class _UserHomeView extends StatefulWidget {
  final String uid;

  const _UserHomeView({required this.uid});

  @override
  State<_UserHomeView> createState() => _UserHomeViewState();
}

class _UserHomeViewState extends State<_UserHomeView>
    with WidgetsBindingObserver {
  bool _waitingForSettingsReturn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HomeWidgetService.syncWidget();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _waitingForSettingsReturn) {
      _waitingForSettingsReturn = false;
      if (mounted) {
        context.read<UserHomeBloc>().add(UserHomeDetectGpsRequested());
      }
    }
  }

  Future<void> _openChangeLocationSheet(UserHomeState homeState) async {
    final homeBloc = context.read<UserHomeBloc>();
    final searchController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Change Location',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                        hintText: 'Enter area or city (e.g. Pallavaram)',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onSubmitted: (value) {
                        homeBloc.add(UserHomeSearchLocationRequested(value));
                        Navigator.pop(sheetContext);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      homeBloc.add(
                        UserHomeSearchLocationRequested(searchController.text),
                      );
                      Navigator.pop(sheetContext);
                    },
                    child: const Text('Search'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        homeBloc.add(
                          UserHomeDetectGpsRequested(
                            openSettingsIfDisabled: true,
                          ),
                        );
                      },
                      icon: const Icon(Icons.my_location, size: 18),
                      label: const Text('Use Current GPS'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        Navigator.pop(sheetContext);
                        final picked = await MapLocationPickerDialog.show(
                          context,
                          initialLat: homeState.activeLocation?.latitude,
                          initialLng: homeState.activeLocation?.longitude,
                        );
                        if (picked != null && mounted) {
                          homeBloc.add(
                            UserHomeSetLocationRequested(
                              picked,
                              manualQuery: picked.area.isNotEmpty
                                  ? picked.area
                                  : picked.label,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Pick on Map'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Popular Areas',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: AppConstants.popularLocations.map((place) {
                  return ActionChip(
                    label: Text(place),
                    onPressed: () {
                      homeBloc.add(UserHomeSearchLocationRequested(place));
                      Navigator.pop(sheetContext);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeCubit = context.watch<ThemeCubit>();

    return BlocConsumer<UserHomeBloc, UserHomeState>(
      listenWhen: (previous, current) =>
          previous.detectingLocation &&
          !current.detectingLocation &&
          current.error != null,
      listener: (context, state) {
        final status = state.locationStatus;
        final bloc = context.read<UserHomeBloc>();
        if (state.shouldOpenLocationSettings) {
          _waitingForSettingsReturn = true;
          if (status == LocationStatus.permissionDeniedForever) {
            LocationService.openAppSettings();
          } else if (status == LocationStatus.serviceDisabled) {
            LocationService.openLocationSettings();
          }
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.error!),
            action: status == LocationStatus.permissionDeniedForever
                ? SnackBarAction(
                    label: 'Settings',
                    onPressed: () {
                      _waitingForSettingsReturn = true;
                      LocationService.openAppSettings();
                    },
                  )
                : status == LocationStatus.serviceDisabled
                ? SnackBarAction(
                    label: 'Enable GPS',
                    onPressed: () {
                      _waitingForSettingsReturn = true;
                      LocationService.openLocationSettings();
                    },
                  )
                : status == LocationStatus.permissionDenied
                ? SnackBarAction(
                    label: 'Allow',
                    onPressed: () => bloc.add(UserHomeDetectGpsRequested()),
                  )
                : null,
          ),
        );
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Nearby PGs'),
            actions: [
              IconButton(
                icon: Icon(
                  state.showMap ? Icons.list_rounded : Icons.map_outlined,
                ),
                tooltip: state.showMap ? 'List View' : 'Map View',
                onPressed: () => context
                    .read<UserHomeBloc>()
                    .add(UserHomeToggleMapRequested()),
              ),
              IconButton(
                icon: Icon(
                  themeCubit.isDark
                      ? Icons.light_mode
                      : Icons.dark_mode_outlined,
                ),
                tooltip: 'Toggle Theme',
                onPressed: () => context.read<ThemeCubit>().toggleTheme(),
              ),
              ValueListenableBuilder<List<AppNotificationItem>>(
                valueListenable: NotificationService.instance.inbox,
                builder: (context, items, _) {
                  final unread = items.where((i) => !i.isRead).length;
                  return IconButton(
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.notifications_outlined),
                    ),
                    tooltip: 'Notifications',
                    onPressed: () {
                      NotificationService.instance.markAllAsRead();
                      context.push('/notifications');
                    },
                  );
                },
              ),
            ],
          ),
          body: Column(
            children: [
              Material(
                color: Theme.of(
                  context,
                ).colorScheme.primaryContainer.withValues(alpha: 0.45),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        state.activeLocation?.isCurrentGps == true
                            ? Icons.my_location
                            : Icons.location_on,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.locationDisplay,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (state.activeLocation == null &&
                          !state.detectingLocation)
                        IconButton(
                          icon: const Icon(Icons.my_location, size: 20),
                          tooltip: 'Detect Current GPS',
                          onPressed: () {
                            if (state.locationStatus ==
                                LocationStatus.permissionDeniedForever) {
                              _waitingForSettingsReturn = true;
                              LocationService.openAppSettings();
                            } else if (state.locationStatus ==
                                LocationStatus.serviceDisabled) {
                              _waitingForSettingsReturn = true;
                              LocationService.openLocationSettings();
                            } else {
                              context.read<UserHomeBloc>().add(
                                UserHomeDetectGpsRequested(
                                  openSettingsIfDisabled: true,
                                ),
                              );
                            }
                          },
                        ),
                      TextButton(
                        onPressed: () => _openChangeLocationSheet(state),
                        child: const Text('Change Location'),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: state.loadingPgs
                    ? const Center(child: CircularProgressIndicator())
                    : state.showMap
                    ? Column(
                        children: [
                          DailyQuoteCard(
                            onNotifyTap: () => NotificationService.instance
                                .showDailyQuoteNow(),
                          ),
                          Expanded(
                            child: PGMapView(
                              pgs: state.nearbyPgs.isNotEmpty
                                  ? state.nearbyPgs.map((e) => e.pg).toList()
                                  : state.allPgs,
                              centerLat: state.activeLocation?.latitude != 0
                                  ? state.activeLocation?.latitude
                                  : null,
                              centerLng: state.activeLocation?.longitude != 0
                                  ? state.activeLocation?.longitude
                                  : null,
                              onOpenDetails: (pg) => context.push(
                                '/user/pg-details/${pg.id}',
                                extra: pg,
                              ),
                            ),
                          ),
                        ],
                      )
                    : BlocBuilder<CompareCubit, List<PGModel>>(
                        builder: (context, compareList) {
                          return ListView(
                            padding: const EdgeInsets.only(bottom: 24),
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
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  10,
                                  16,
                                  4,
                                ),
                                child: Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    Text(
                                      'Nearby PG Hostels (${state.nearbyPgs.length})',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (compareList.isNotEmpty)
                                      Wrap(
                                        spacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          FilledButton.tonalIcon(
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
                                            icon: const Icon(
                                              Icons.compare_arrows,
                                              size: 18,
                                            ),
                                            label: Text(
                                              'Compare (${compareList.length})',
                                            ),
                                          ),
                                          if (state.nearbyPgs.length >= 2)
                                            TextButton(
                                              onPressed: () {
                                                context
                                                    .read<CompareCubit>()
                                                    .setItems(
                                                      state.nearbyPgs
                                                          .map((e) => e.pg)
                                                          .toList(),
                                                    );
                                                context.push('/user/compare');
                                              },
                                              child: const Text('Compare All'),
                                            ),
                                          IconButton(
                                            icon: const Icon(Icons.close),
                                            tooltip: 'Cancel Compare',
                                            onPressed: () => context
                                                .read<CompareCubit>()
                                                .clear(),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                              if (state.detectingLocation)
                                const Padding(
                                  padding: EdgeInsets.all(32),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              else if (state.nearbyPgs.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Card(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Column(
                                        children: [
                                          const Icon(
                                            Icons.location_off_outlined,
                                            size: 54,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(height: 12),
                                          const Text(
                                            'No PG hostels available in this location.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          const Text(
                                            'Try searching a different area or browse all available PGs.',
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 16),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: OutlinedButton(
                                                  onPressed: () =>
                                                      _openChangeLocationSheet(
                                                        state,
                                                      ),
                                                  child: const Text(
                                                    'Change Location',
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: ElevatedButton(
                                                  onPressed: () => context.go(
                                                    '/user/all-pgs',
                                                  ),
                                                  child: const Text('All PGs'),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                              else
                                ...state.nearbyPgs.map((item) {
                                  final pg = item.pg;
                                  final isFav = state.favouritePgIds.contains(
                                    pg.id,
                                  );
                                  final inCompare = compareList.any(
                                    (c) => c.id == pg.id,
                                  );
                                  return PGCard(
                                    pg: pg,
                                    distanceKm: item.distanceKm,
                                    isFavourite: isFav,
                                    onFavouriteToggle: widget.uid.isEmpty
                                        ? null
                                        : () => context
                                              .read<UserHomeBloc>()
                                              .add(
                                                UserHomeToggleFavouriteRequested(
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
                                }),
                            ],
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
