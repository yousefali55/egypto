import 'package:egypto/features/location/data/models/location_place.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';

typedef PropertyDetailsMapBuilder = Widget Function({
  required LocationCoordinates location,
  required VoidCallback onMapReady,
  required VoidCallback onMapError,
});

class PropertyLocationMapViewer extends StatefulWidget {
  const PropertyLocationMapViewer({
    super.key,
    required this.location,
    this.mapBuilder,
  });

  final LocationCoordinates location;
  final PropertyDetailsMapBuilder? mapBuilder;

  @override
  State<PropertyLocationMapViewer> createState() =>
      _PropertyLocationMapViewerState();
}

class _PropertyLocationMapViewerState extends State<PropertyLocationMapViewer> {
  bool _mapLoading = true;
  bool _mapFailed = false;
  int _mapGeneration = 0;

  void _onMapReady() {
    if (mounted) setState(() => _mapLoading = false);
  }

  void _onMapError() {
    if (!mounted) return;
    setState(() {
      _mapLoading = false;
      _mapFailed = true;
    });
  }

  void _retryMap() {
    setState(() {
      _mapLoading = true;
      _mapFailed = false;
      _mapGeneration++;
    });
  }

  Widget _buildMap() {
    final builder = widget.mapBuilder;
    if (builder != null) {
      return builder(
        location: widget.location,
        onMapReady: _onMapReady,
        onMapError: _onMapError,
      );
    }

    final location = widget.location;
    return FlutterMap(
      key: ValueKey(_mapGeneration),
      options: MapOptions(
        initialCenter: LatLng(location.latitude, location.longitude),
        initialZoom: 14,
        onMapReady: _onMapReady,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'org.egypto.app',
          tileProvider: NetworkTileProvider(
            cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(
              maxCacheSize: 128 * 1024 * 1024,
            ),
          ),
          errorTileCallback: (_, _, _) => _onMapError(),
        ),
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
    return Scaffold(
      appBar: AppBar(title: Text(strings.propertyDetailsMapButton)),
      body: Stack(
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
                      SizedBox(height: 12.h),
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
                borderRadius: BorderRadius.circular(12.r),
                color: Theme.of(context).colorScheme.surface,
                child: Padding(
                  padding: EdgeInsets.all(12.r),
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
    );
  }
}
