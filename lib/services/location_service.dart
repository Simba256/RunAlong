import 'dart:async';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import '../constants/app_constants.dart';

class LocationService {
  StreamSubscription<Position>? _positionStreamSubscription;
  Position? _lastPosition;
  Position? _previousPosition;
  DateTime? _lastPositionTime;

  double _totalDistance = 0.0; // in meters
  final List<double> _recentSpeeds = []; // for pace calculation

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
    _lastPositionTime = null;

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: AppConstants.locationUpdateDistanceFilter,
    );

    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      if (_lastPosition != null && _lastPositionTime != null) {
        // Calculate distance from last position
        final distance = _calculateDistance(
          _lastPosition!.latitude,
          _lastPosition!.longitude,
          position.latitude,
          position.longitude,
        );

        // Only add if movement is significant to avoid GPS jitter
        if (distance > AppConstants.minSignificantMovement) {
          _totalDistance += distance;

          // Calculate speed based on actual time difference
          final timeDiff = position.timestamp.difference(_lastPositionTime!).inSeconds;
          if (timeDiff > 0) {
            final speed = distance / timeDiff; // meters per second

            // Add outlier detection to filter GPS glitches
            if (_recentSpeeds.isNotEmpty) {
              final avgSpeed = _recentSpeeds.reduce((a, b) => a + b) / _recentSpeeds.length;
              // Ignore speeds that are 3x different from average (likely GPS errors)
              // or unrealistically high (> 15 m/s = 54 km/h = very fast sprint)
              if (speed < avgSpeed * 3 && speed < 15.0) {
                _addSpeed(speed);
              }
            } else {
              // First speed sample, accept if reasonable (< 15 m/s)
              if (speed < 15.0) {
                _addSpeed(speed);
              }
            }
          }
        }
      }

      _previousPosition = _lastPosition;
      _lastPosition = position;
      _lastPositionTime = position.timestamp;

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

  // Add speed to recent speeds list with size limit
  void _addSpeed(double speed) {
    _recentSpeeds.add(speed);
    if (_recentSpeeds.length > AppConstants.speedSampleSize) {
      _recentSpeeds.removeAt(0);
    }
  }

  // Reset tracking data
  void reset() {
    _totalDistance = 0.0;
    _recentSpeeds.clear();
    _lastPosition = null;
    _previousPosition = null;
    _lastPositionTime = null;
    _startTime = null;
  }

  // Dispose resources
  void dispose() {
    stopTracking();
  }
}
