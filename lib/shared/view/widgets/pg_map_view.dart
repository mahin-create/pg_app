import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:pg_app/shared/model/pg_model.dart';
import 'pg_image.dart';

class PGMapView extends StatefulWidget {
  final List<PGModel> pgs;
  final double? centerLat;
  final double? centerLng;
  final ValueChanged<PGModel> onOpenDetails;

  const PGMapView({
    super.key,
    required this.pgs,
    this.centerLat,
    this.centerLng,
    required this.onOpenDetails,
  });

  @override
  State<PGMapView> createState() => _PGMapViewState();
}

class _PGMapViewState extends State<PGMapView> {
  PGModel? _selectedPg;

  @override
  Widget build(BuildContext context) {
    final mappedPgs = widget.pgs.where((p) => p.hasCoordinates).toList();
    final initialCenter = LatLng(
      widget.centerLat ??
          (mappedPgs.isNotEmpty ? mappedPgs.first.latitude! : 13.0827),
      widget.centerLng ??
          (mappedPgs.isNotEmpty ? mappedPgs.first.longitude! : 80.2707),
    );

    if (mappedPgs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.map_outlined, size: 64, color: Colors.grey),
              const SizedBox(height: 12),
              const Text(
                'No PG locations pinned on map yet.',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 6),
              Text(
                'Switch to List View or add map coordinates when listing a PG.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: 12.5,
            onTap: (_, _) => setState(() => _selectedPg = null),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.pg_app',
            ),
            MarkerLayer(
              markers: mappedPgs.map((pg) {
                final isSelected = _selectedPg?.id == pg.id;
                return Marker(
                  point: LatLng(pg.latitude!, pg.longitude!),
                  width: 92,
                  height: 44,
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPg = pg),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.orange.shade700
                            : Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '₹${(pg.minRent / 1000).toStringAsFixed(1)}k',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        if (_selectedPg != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Card(
              elevation: 6,
              child: InkWell(
                onTap: () => widget.onOpenDetails(_selectedPg!),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: _selectedPg!.photos.isNotEmpty
                            ? PGImage(
                                source: _selectedPg!.photos.first,
                                width: 72,
                                height: 72,
                              )
                            : Container(
                                width: 72,
                                height: 72,
                                color: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                                child: const Icon(Icons.apartment),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selectedPg!.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _selectedPg!.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_selectedPg!.rentRangeLabel} • ${_selectedPg!.gender}',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
