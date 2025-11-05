import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class RaceMapWidget extends StatefulWidget {
  final LatLng? currentPosition;
  final List<LatLng> routePoints;

  const RaceMapWidget({
    super.key,
    this.currentPosition,
    required this.routePoints,
  });

  @override
  State<RaceMapWidget> createState() => _RaceMapWidgetState();
}

class _RaceMapWidgetState extends State<RaceMapWidget> {
  final MapController _mapController = MapController();
  LatLng? _startPosition;

  @override
  void initState() {
    super.initState();
    // Set start position if route points are available
    if (widget.routePoints.isNotEmpty) {
      _startPosition = widget.routePoints.first;
    }
  }

  @override
  void didUpdateWidget(RaceMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update start position if it's the first point
    if (_startPosition == null && widget.routePoints.isNotEmpty) {
      _startPosition = widget.routePoints.first;
    }

    // Auto-center map on current position
    if (widget.currentPosition != null) {
      _centerMapOnRoute();
    }
  }

  void _centerMapOnRoute() {
    if (widget.routePoints.isEmpty) return;

    // Calculate bounds to fit the entire route
    double minLat = widget.routePoints.first.latitude;
    double maxLat = widget.routePoints.first.latitude;
    double minLng = widget.routePoints.first.longitude;
    double maxLng = widget.routePoints.first.longitude;

    for (final point in widget.routePoints) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    // Add padding to bounds
    final latPadding = (maxLat - minLat) * 0.2;
    final lngPadding = (maxLng - minLng) * 0.2;

    final bounds = LatLngBounds(
      LatLng(minLat - latPadding, minLng - lngPadding),
      LatLng(maxLat + latPadding, maxLng + lngPadding),
    );

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(50),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Default center (will be overridden by current position or route)
    final center = widget.currentPosition ??
        _startPosition ??
        const LatLng(0, 0);

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 16.0,
        minZoom: 3.0,
        maxZoom: 18.0,
      ),
      children: [
        // OpenStreetMap tile layer
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.run_along',
          maxZoom: 19,
        ),

        // Route polyline
        if (widget.routePoints.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: widget.routePoints,
                strokeWidth: 4.0,
                color: const Color(0xFFFC4C02), // Orange color matching the app theme
              ),
            ],
          ),

        // Markers layer
        MarkerLayer(
          markers: [
            // Start position marker
            if (_startPosition != null)
              Marker(
                point: _startPosition!,
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.flag,
                  color: Colors.green,
                  size: 40,
                ),
              ),

            // Current position marker
            if (widget.currentPosition != null)
              Marker(
                point: widget.currentPosition!,
                width: 30,
                height: 30,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}
