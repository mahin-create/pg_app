import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/view/widgets/pg_image.dart';
import 'package:pg_app/features/auth/viewmodel/auth_bloc.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'package:pg_app/features/user/viewmodel/compare/compare_cubit.dart';
import 'package:pg_app/features/user/viewmodel/pg_details/pg_details_bloc.dart';
import 'package:pg_app/features/user/viewmodel/pg_details/pg_details_event.dart';
import 'package:pg_app/features/user/viewmodel/pg_details/pg_details_state.dart';

class PGDetailsPage extends StatelessWidget {
  final String pgId;
  final PGModel? initialPg;

  const PGDetailsPage({super.key, required this.pgId, this.initialPg});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final uid = authState is Authenticated ? authState.uid : '';
    final isUser = authState is Authenticated && authState.role == 'user';

    return BlocProvider(
      create: (ctx) => PGDetailsBloc(ctx.read<PGRepository>())
        ..add(PGDetailsStarted(pgId: pgId, uid: uid, initialPg: initialPg)),
      child: _PGDetailsView(uid: uid, isUser: isUser),
    );
  }
}

class _PGDetailsView extends StatefulWidget {
  final String uid;
  final bool isUser;

  const _PGDetailsView({required this.uid, required this.isUser});

  @override
  State<_PGDetailsView> createState() => _PGDetailsViewState();
}

class _PGDetailsViewState extends State<_PGDetailsView> {
  final PageController _pageController = PageController();
  int _photoIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _callOwner(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Contact number: $phone')));
    }
  }

  Future<void> _openInMaps(PGModel pg) async {
    if (pg.hasCoordinates) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _PGFullMapPage(
            pg: pg,
            onOpenExternal: () => _launchExternalMaps(pg),
          ),
        ),
      );
      return;
    }
    await _launchExternalMaps(pg);
  }

  Future<void> _launchExternalMaps(PGModel pg) async {
    final geoUri = pg.hasCoordinates
        ? Uri.parse(
            'geo:${pg.latitude},${pg.longitude}?q=${pg.latitude},${pg.longitude}(${Uri.encodeComponent(pg.name)})',
          )
        : Uri.parse('geo:0,0?q=${Uri.encodeComponent(pg.address)}');

    final webUri = pg.hasCoordinates
        ? Uri.parse(
            'https://www.google.com/maps/search/?api=1&query=${pg.latitude},${pg.longitude}',
          )
        : Uri.parse(
            'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(pg.address)}',
          );

    if (await canLaunchUrl(geoUri)) {
      await launchUrl(geoUri, mode: LaunchMode.externalApplication);
      return;
    }
    if (await canLaunchUrl(webUri)) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Location: ${pg.address}')),
      );
    }
  }

  Future<void> _sharePg(PGModel pg) async {
    final text =
        'Check out ${pg.name} (${pg.gender})\n'
        'Rent: ${pg.rentRangeLabel}/month\n'
        'Location: ${pg.address}\n'
        'Features: ${pg.ac ? "AC" : "Non-AC"}, ${pg.food ? "With Food" : "Without Food"}, ${pg.features.join(", ")}\n'
        'Contact: ${pg.contactPhone}';
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PGDetailsBloc, PGDetailsState>(
      builder: (context, state) {
        if (state.loading && state.pg == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final pg = state.pg;
        if (pg == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('PG Details')),
            body: const Center(child: Text('PG hostel not found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(pg.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.share_outlined),
                tooltip: 'Share PG',
                onPressed: () => _sharePg(pg),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGallery(pg),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pg.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${pg.rentRangeLabel} / month',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Chip(label: Text(pg.gender)),
                        ],
                      ),
                      if (widget.isUser) ...[
                        const SizedBox(height: 14),
                        BlocBuilder<CompareCubit, List<PGModel>>(
                          builder: (context, compareList) {
                            final inCompare = compareList.any(
                              (item) => item.id == pg.id,
                            );
                            return Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      context.read<PGDetailsBloc>().add(
                                        PGDetailsToggleFavouriteRequested(
                                          uid: widget.uid,
                                          pgId: pg.id,
                                        ),
                                      );
                                    },
                                    icon: Icon(
                                      state.isFavourite
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: state.isFavourite
                                          ? Colors.red
                                          : null,
                                    ),
                                    label: Text(
                                      state.isFavourite
                                          ? 'Favourited'
                                          : 'Favourite',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      context.read<CompareCubit>().toggle(pg);
                                    },
                                    icon: Icon(
                                      inCompare
                                          ? Icons.check_circle
                                          : Icons.compare_arrows,
                                    ),
                                    label: Text(
                                      inCompare ? 'In Compare' : 'Compare',
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        BlocBuilder<CompareCubit, List<PGModel>>(
                          builder: (context, compareList) {
                            if (compareList.length < 2) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: FilledButton.icon(
                                onPressed: () => context.push('/user/compare'),
                                icon: const Icon(Icons.compare),
                                label: Text(
                                  'Compare ${compareList.length} Selected PGs',
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                      const SizedBox(height: 18),
                      _sectionTitle('Amenities & Room Info'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _FeaturePill(
                            icon: Icons.ac_unit,
                            label: pg.ac ? 'AC Room' : 'Non-AC Room',
                          ),
                          _FeaturePill(
                            icon: Icons.restaurant,
                            label: pg.food ? 'With Food' : 'Without Food',
                          ),
                          ...pg.sharing.map(
                            (s) => _FeaturePill(
                              icon: Icons.bed_outlined,
                              label: s,
                            ),
                          ),
                          ...pg.features.map(
                            (f) => _FeaturePill(
                              icon: Icons.check_circle_outline,
                              label: f,
                            ),
                          ),
                        ],
                      ),
                      if (pg.description.trim().isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _sectionTitle('About this PG'),
                        const SizedBox(height: 6),
                        Text(pg.description),
                      ],
                      const SizedBox(height: 18),
                      _sectionTitle('Contact Details'),
                      const SizedBox(height: 8),
                      Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          leading: const Icon(Icons.phone),
                          title: Text(
                            pg.contactPhone.isEmpty
                                ? 'Not provided'
                                : pg.contactPhone,
                          ),
                          subtitle: pg.ownerEmail.isNotEmpty
                              ? Text(pg.ownerEmail)
                              : null,
                          trailing: pg.contactPhone.isNotEmpty
                              ? FilledButton.icon(
                                  onPressed: () => _callOwner(pg.contactPhone),
                                  icon: const Icon(Icons.call, size: 18),
                                  label: const Text('Call'),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _sectionTitle('Location'),
                          TextButton.icon(
                            onPressed: () => _openInMaps(pg),
                            icon: const Icon(Icons.directions, size: 18),
                            label: const Text('Open Map'),
                          ),
                        ],
                      ),
                      Text(pg.address),
                      const SizedBox(height: 10),
                      if (pg.hasCoordinates)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            height: 200,
                            child: FlutterMap(
                              options: MapOptions(
                                initialCenter: LatLng(
                                  pg.latitude!,
                                  pg.longitude!,
                                ),
                                initialZoom: 15,
                              ),
                              children: [
                                TileLayer(
                                  urlTemplate:
                                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                  userAgentPackageName: 'com.example.pg_app',
                                ),
                                MarkerLayer(
                                  markers: [
                                    Marker(
                                      point: LatLng(
                                        pg.latitude!,
                                        pg.longitude!,
                                      ),
                                      width: 40,
                                      height: 40,
                                      child: const Icon(
                                        Icons.location_on,
                                        color: Colors.red,
                                        size: 38,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGallery(PGModel pg) {
    if (pg.photos.isEmpty) {
      return Container(
        height: 220,
        width: double.infinity,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Icon(
          Icons.apartment_rounded,
          size: 72,
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        SizedBox(
          height: 240,
          child: PageView.builder(
            controller: _pageController,
            itemCount: pg.photos.length,
            onPageChanged: (idx) => setState(() => _photoIndex = idx),
            itemBuilder: (_, index) => PGImage(
              source: pg.photos[index],
              height: 240,
              width: double.infinity,
            ),
          ),
        ),
        if (pg.photos.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${_photoIndex + 1} / ${pg.photos.length}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeaturePill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(avatar: Icon(icon, size: 16), label: Text(label));
  }
}

class _PGFullMapPage extends StatelessWidget {
  final PGModel pg;
  final VoidCallback onOpenExternal;

  const _PGFullMapPage({required this.pg, required this.onOpenExternal});

  @override
  Widget build(BuildContext context) {
    final point = LatLng(pg.latitude!, pg.longitude!);
    return Scaffold(
      appBar: AppBar(
        title: Text(pg.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.directions),
            tooltip: 'Open in Google Maps',
            onPressed: onOpenExternal,
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(initialCenter: point, initialZoom: 16),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.pg_app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: point,
                    width: 48,
                    height: 48,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 44,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Card(
              elevation: 6,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      pg.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(pg.address),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: onOpenExternal,
                      icon: const Icon(Icons.directions),
                      label: const Text('Get Directions in Google Maps'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
