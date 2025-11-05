import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../constants/app_constants.dart';
import '../services/location_service.dart';

class LocationProvider with ChangeNotifier {
  final LocationService _locationService;
  Timer? _updateTimer;

  // Constructor with dependency injection
  LocationProvider({LocationService? locationService})
      : _locationService = locationService ?? LocationService();

  Position? _currentPosition;
  double _distance = 0.0;
  double _pace = 0.0;
  int _elapsedTime = 0;
  bool _isTracking = false;
  String? _errorMessage;
  final List<LatLng> _routePoints = [];

  // Getters
  Position? get currentPosition => _currentPosition;
  double get distance => _distance;
  double get pace => _pace;
  int get elapsedTime => _elapsedTime;
  bool get isTracking => _isTracking;
  String? get errorMessage => _errorMessage;
  List<LatLng> get routePoints => List.unmodifiable(_routePoints);

  // Formatted getters
  String get distanceKm => (_distance / 1000).toStringAsFixed(2);

  String get paceFormatted {
    if (_pace == 0) return '--:--';
    final minutes = _pace.floor();
    final seconds = ((_pace - minutes) * 60).round();
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get elapsedTimeFormatted {
    final hours = _elapsedTime ~/ 3600;
    final minutes = (_elapsedTime % 3600) ~/ 60;
    final seconds = _elapsedTime % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Check and request permissions
  Future<bool> requestPermissions() async {
    final hasPermission = await _locationService.checkAndRequestPermissions();
    if (!hasPermission) {
      _errorMessage = 'Location permission denied. Please enable location services.';
      notifyListeners();
    } else {
      _errorMessage = null;
    }
    return hasPermission;
  }

  // Start tracking
  Future<void> startTracking() async {
    if (_isTracking) return;

    final hasPermission = await requestPermissions();
    if (!hasPermission) return;

    _isTracking = true;
    _errorMessage = null;
    notifyListeners();

    await _locationService.startTracking(
      onLocationUpdate: (position, distance, pace) {
        _currentPosition = position;
        _distance = distance;
        _pace = pace;
        _elapsedTime = _locationService.elapsedTime;

        // Add position to route points (limit size to prevent memory issues)
        _routePoints.add(LatLng(position.latitude, position.longitude));
        if (_routePoints.length > AppConstants.maxRoutePoints) {
          _routePoints.removeRange(0, _routePoints.length - AppConstants.maxRoutePoints);
        }

        notifyListeners();
      },
    );

    // Start a timer to update elapsed time every second
    _updateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isTracking) {
        final newElapsedTime = _locationService.elapsedTime;
        if (newElapsedTime != _elapsedTime) {
          _elapsedTime = newElapsedTime;
          notifyListeners();
        }
      }
    });
  }

  // Stop tracking
  void stopTracking() {
    _updateTimer?.cancel();
    _updateTimer = null;
    _locationService.stopTracking();
    _isTracking = false;
    notifyListeners();
  }

  // Reset all tracking data
  void reset() {
    _updateTimer?.cancel();
    _updateTimer = null;
    _locationService.reset();
    _currentPosition = null;
    _distance = 0.0;
    _pace = 0.0;
    _elapsedTime = 0;
    _isTracking = false;
    _errorMessage = null;
    _routePoints.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    _locationService.dispose();
    super.dispose();
  }
}
