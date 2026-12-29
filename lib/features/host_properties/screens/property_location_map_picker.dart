import 'package:egypto/features/location/data/models/location_place.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

typedef PropertyLocationMapBuilder = Widget Function({
  required LocationCoordinates initialCenter,
  required LocationCoordinates? selectedLocation,
  required ValueChanged<LocationCoordinates> onMapTap,
  required VoidCallback onMapReady,
  required VoidCallback onMapError,
});

class PropertyLocationMapPicker extends StatefulWidget {
  const PropertyLocationMapPicker({
    super.key,
    this.initialLocation,
    this.mapBuilder,
  });

  final LocationCoordinates? initialLocation;
  final PropertyLocationMapBuilder? mapBuilder;

  @override
  State<PropertyLocationMapPicker> createState() =>
      _PropertyLocationMapPickerState();
}

class _PropertyLocationMapPickerState extends State<PropertyLocationMapPicker> {
  static const _egyptCenter = LocationCoordinates(
    latitude: 26.8206,
    longitude: 30.8025,
  );

  late LocationCoordinates? _selectedLocation = widget.initialLocation;
  bool _mapLoading = true;
  bool _mapFailed = false;
  int _mapGeneration = 0;

  void _onMapReady() {
    if (!mounted) return;
    setState(() => _mapLoading = false);
  }

  void _onMapError() {
    if (!mounted) return;
    setState(() {
      _mapLoading = false;
      _mapFailed = true;
    });
  }

  void _onMapTap(LocationCoordinates coordinates) {
    if (!mounted) return;
    setState(() => _selectedLocation = coordinates);
  }

  void _retryMap() {
    setState(() {
      _mapFailed = false;
      _mapLoading = true;
      _mapGeneration++;
    });
  }

  Widget _buildMap() {
    final builder = widget.mapBuilder;
    final center = widget.initialLocation ?? _egyptCenter;
    if (builder != null) {
      return builder(
        initialCenter: center,
        selectedLocation: _selectedLocation,
        onMapTap: _onMapTap,
        onMapReady: _onMapReady,
        onMapError: _onMapError,
      );
    }

    return FlutterMap(
      key: ValueKey(_mapGeneration),
      options: MapOptions(
        initialCenter: LatLng(center.latitude, center.longitude),
        initialZoom: widget.initialLocation == null ? 5.2 : 14,
        onMapReady: _onMapReady,
        onTap: (_, point) => _onMapTap(
          LocationCoordinates(
            latitude: point.latitude,
            longitude: point.longitude,
          ),
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.egypto',
          tileProvider: NetworkTileProvider(
            headers: const {
              'User-Agent': 'Egypto Flutter app (+https://api.egyptoasset.com)',
            },
            cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(
              maxCacheSize: 128 * 1024 * 1024,
            ),
          ),
          errorTileCallback: (_, _, _) => _onMapError(),
        ),
        if (_selectedLocation case final location?)
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(location.latitude, location.longitude),
                width: 48,
                height: 56,
                child: Semantics(
                  label: S.of(context).propertyLocationMapMarker,
                  child: const Icon(
                    Icons.location_pin,
                    color: Colors.red,
                    size: 48,
                  ),
                ),
              ),
            ],
          ),
        const Align(
          alignment: Alignment.bottomRight,
          child: SafeArea(
            minimum: EdgeInsets.all(6),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(color: Colors.black87, fontSize: 11),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final selectedLocation = _selectedLocation;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: strings.cancelLocationSelection,
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
        title: Text(strings.propertyLocationMapTitle),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: _buildMap()),
                if (_mapLoading)
                  Positioned.fill(
                    child: ColoredBox(
                      color: Theme.of(context).scaffoldBackgroundColor
                          .withValues(alpha: 0.78),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 12),
                            Text(strings.propertyLocationMapLoading),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (_mapFailed)
                  PositionedDirectional(
                    top: 12,
                    start: 12,
                    end: 12,
                    child: Material(
                      elevation: 3,
                      borderRadius: BorderRadius.circular(12),
                      color: Theme.of(context).colorScheme.surface,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(strings.propertyLocationMapLoadFailure),
                            TextButton(
                              onPressed: _retryMap,
                              child: Text(strings.retry),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(strings.propertyLocationMapTapHint),
                if (selectedLocation != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${selectedLocation.latitude}, '
                      '${selectedLocation.longitude}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed:
                      selectedLocation == null || _mapLoading || _mapFailed
                      ? null
                      : () => Navigator.of(context).pop(selectedLocation),
                  child: Text(strings.confirmPropertyLocation),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(strings.cancelLocationSelection),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
