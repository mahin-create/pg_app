import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:pg_app/core/services/location/location_service.dart';

class MapLocationPickerDialog extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;
  final String? initialAddress;

  const MapLocationPickerDialog({
    super.key,
    this.initialLat,
    this.initialLng,
    this.initialAddress,
  });

  static Future<ResolvedLocation?> show(
    BuildContext context, {
    double? initialLat,
    double? initialLng,
    String? initialAddress,
  }) {
    return showDialog<ResolvedLocation>(
      context: context,
      builder: (_) => MapLocationPickerDialog(
        initialLat: initialLat,
        initialLng: initialLng,
        initialAddress: initialAddress,
      ),
    );
  }

  @override
  State<MapLocationPickerDialog> createState() =>
      _MapLocationPickerDialogState();
}

class _MapLocationPickerDialogState extends State<MapLocationPickerDialog> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  late LatLng _selected;
  String _addressLabel = '';
  String _area = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _selected = LatLng(
      widget.initialLat ?? 13.0827,
      widget.initialLng ?? 80.2707,
    );
    _addressLabel = widget.initialAddress ?? '';
    if (_addressLabel.isEmpty) {
      _resolvePin(_selected);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _resolvePin(LatLng point) async {
    setState(() {
      _selected = point;
      _busy = true;
    });
    final resolved = await LocationService.reverseGeocode(
      point.latitude,
      point.longitude,
    );
    if (!mounted) return;
    setState(() {
      _addressLabel = resolved.label;
      _area = resolved.area;
      _busy = false;
    });
  }

  Future<void> _searchPlace() async {
    final q = _searchController.text.trim();
    if (q.isEmpty) return;
    setState(() => _busy = true);
    final res = await LocationService.searchPlace(q);
    if (!mounted) return;
    setState(() => _busy = false);
    if (res == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Place not found. Try another query.')),
      );
      return;
    }
    final next = LatLng(res.latitude, res.longitude);
    setState(() {
      _selected = next;
      _addressLabel = res.label;
      _area = res.area;
    });
    _mapController.move(next, 15);
  }

  Future<void> _useCurrentGps() async {
    setState(() => _busy = true);
    final result = await LocationService.detectCurrentLocationWithStatus();
    if (!mounted) return;
    setState(() => _busy = false);
    final res = result.location;
    if (res == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message ?? 'Unable to access GPS. Please enable location.',
          ),
          action: result.status == LocationStatus.permissionDeniedForever
              ? SnackBarAction(
                  label: 'Settings',
                  onPressed: LocationService.openAppSettings,
                )
              : result.status == LocationStatus.serviceDisabled
              ? SnackBarAction(
                  label: 'Enable GPS',
                  onPressed: LocationService.openLocationSettings,
                )
              : null,
        ),
      );
      return;
    }
    final next = LatLng(res.latitude, res.longitude);
    setState(() {
      _selected = next;
      _addressLabel = res.label;
      _area = res.area;
    });
    _mapController.move(next, 15);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 500,
        child: Column(
          children: [
            AppBar(
              title: const Text('Pick PG Map Location'),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.my_location),
                  tooltip: 'Use Current GPS',
                  onPressed: _busy ? null : _useCurrentGps,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search area (e.g. Pallavaram, Chennai)',
                        isDense: true,
                        prefixIcon: Icon(Icons.search),
                      ),
                      onSubmitted: (_) => _searchPlace(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _busy ? null : _searchPlace,
                    child: const Text('Go'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _selected,
                      initialZoom: 14,
                      onTap: (_, point) => _resolvePin(point),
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
                            point: _selected,
                            width: 44,
                            height: 44,
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (_busy)
                    const Positioned.fill(
                      child: ColoredBox(
                        color: Color(0x33000000),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _addressLabel.isEmpty
                        ? 'Tap on the map to pin location'
                        : _addressLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop(
                        ResolvedLocation(
                          latitude: _selected.latitude,
                          longitude: _selected.longitude,
                          label: _addressLabel.isNotEmpty
                              ? _addressLabel
                              : '${_selected.latitude.toStringAsFixed(4)}, ${_selected.longitude.toStringAsFixed(4)}',
                          area: _area,
                        ),
                      );
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Confirm Location'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
