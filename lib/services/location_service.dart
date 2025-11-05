import 'dart:async';
import 'dart:math';
import 'package:geolocator/geolocator.dart';

class LocationService {
  StreamSubscription<Position>? _positionStreamSubscription;
  Position? _lastPosition;
  Position? _previousPosition;

  double _totalDistance = 0.0; // in meters
  final List<double> _recentSpeeds = []; // for pace calculation
  static const int _speedSampleSize = 10; // samples for rolling average

  DateTime? _startTime;

  // Getters
  double get totalDistance => _totalDistance;
  Position? get currentPosition => _lastPosition;

  // Calculate pace in min/km
  double get currentPace {
    if (_recentSpeeds.isEmpty) return 0.0;

    final avgSpeed = _recentSpeeds.reduce((a, b) => a + b) / _recentSpeeds.length;
    if (avgSpeed <= 0) return 0.0;

    // Convert m/s to min/km
    // pace (min/km) = 1000 / (speed_m/s * 60)
    return 1000 / (avgSpeed * 60);
  }

  // Get elapsed time in seconds
  int get elapsedTime {
    if (_startTime == null) return 0;
    return DateTime.now().difference(_startTime!).inSeconds;
  }

  // Check and request location permissions
  Future<bool> checkAndRequestPermissions() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Try to open location settings
      await Geolocator.openLocationSettings();
      return false;
    }

    // Check location permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permission permanently denied, open app settings
      await Geolocator.openAppSettings();
      return false;
    }

    return true;
  }

  // Start tracking location
  Future<void> startTracking({
    required Function(Position position, double distance, double pace) onLocationUpdate,
  }) async {
    _startTime = DateTime.now();
    _totalDistance = 0.0;
    _recentSpeeds.clear();
    _lastPosition = null;
    _previousPosition = null;

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0, // Update continuously, not just when moving
    );

    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      if (_lastPosition != null) {
        // Calculate distance from last position
        final distance = _calculateDistance(
          _lastPosition!.latitude,
          _lastPosition!.longitude,
          position.latitude,
          position.longitude,
        );

        // Only add if movement is significant (> 0.5 meters to avoid GPS jitter)
        // Reduced from 2 meters to be more responsive for walking
        if (distance > 0.5) {
          _totalDistance += distance;

          // Calculate and store speed for pace
          // Use device's speed if available, otherwise calculate from distance/time
          final speed = position.speed > 0 ? position.speed : distance / 1.0; // assume 1 second interval
          _recentSpeeds.add(speed);
          if (_recentSpeeds.length > _speedSampleSize) {
            _recentSpeeds.removeAt(0);
          }
        }
      }

      _previousPosition = _lastPosition;
      _lastPosition = position;

      // Callback with updated data
      onLocationUpdate(position, _totalDistance, currentPace);
    });
  }

  // Stop tracking location
  void stopTracking() {
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
  }

  // Calculate distance between two coordinates using Haversine formula
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371000; // meters

    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  // Reset tracking data
  void reset() {
    _totalDistance = 0.0;
    _recentSpeeds.clear();
    _lastPosition = null;
    _previousPosition = null;
    _startTime = null;
  }

  // Dispose resources
  void dispose() {
    stopTracking();
  }
}
