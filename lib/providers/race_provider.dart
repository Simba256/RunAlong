import 'dart:async';
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';
import '../models/race.dart';
import '../models/runner.dart';
import '../services/firebase_service.dart';

class RaceProvider with ChangeNotifier {
  final FirebaseService _firebaseService;

  Race? _currentRace;
  String? _currentRunnerId;
  String? _errorMessage;
  bool _isLoading = false;
  Timer? _updateTimer;

  // Constructor with dependency injection
  RaceProvider({required FirebaseService firebaseService})
      : _firebaseService = firebaseService;

  // Getters
  Race? get currentRace => _currentRace;
  String? get currentRunnerId => _currentRunnerId;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isInRace => _currentRace != null && _currentRunnerId != null;

  // Get current runner
  Runner? get currentRunner {
    if (_currentRace == null || _currentRunnerId == null) return null;
    return _currentRace!.getRunner(_currentRunnerId!);
  }

  // Get other runners (excluding current runner)
  List<Runner> get otherRunners {
    if (_currentRace == null || _currentRunnerId == null) return [];
    return _currentRace!.getRunnersExcept(_currentRunnerId!);
  }

  // Create a new race
  Future<String?> createRace(String runnerName) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _currentRunnerId = _firebaseService.generateRunnerId();
      final raceId = await _firebaseService.createRace(_currentRunnerId!, runnerName);

      // Start listening to race updates
      _firebaseService.listenToRace(raceId, (race) {
        _currentRace = race;
        notifyListeners();
      });

      _isLoading = false;
      notifyListeners();

      return raceId;
    } catch (e) {
      _errorMessage = 'Failed to create race: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Join an existing race
  Future<bool> joinRace(String raceId, String runnerName) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Check if race exists
      final exists = await _firebaseService.raceExists(raceId);
      if (!exists) {
        _errorMessage = 'Race not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentRunnerId = _firebaseService.generateRunnerId();
      final success = await _firebaseService.joinRace(raceId, _currentRunnerId!, runnerName);

      if (success) {
        // Start listening to race updates
        _firebaseService.listenToRace(raceId, (race) {
          _currentRace = race;
          notifyListeners();
        });
      } else {
        _errorMessage = 'Failed to join race. Race may be inactive.';
      }

      _isLoading = false;
      notifyListeners();

      return success;
    } catch (e) {
      _errorMessage = 'Failed to join race: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Start automatic updates (every 1 second for real-time tracking)
  void startAutoUpdate({
    required double Function() getDistance,
    required double Function() getPace,
    required int Function() getElapsedTime,
    double? Function()? getLatitude,
    double? Function()? getLongitude,
  }) {
    // Cancel existing timer if any
    _updateTimer?.cancel();

    // Update immediately
    // Note: We no longer send elapsedTime - it's calculated from race start time
    _updateRunnerStats(
      distance: getDistance(),
      pace: getPace(),
      latitude: getLatitude?.call(),
      longitude: getLongitude?.call(),
    );

    // Then update at configured interval for real-time tracking
    _updateTimer = Timer.periodic(AppConstants.statsUpdateInterval, (timer) {
      _updateRunnerStats(
        distance: getDistance(),
        pace: getPace(),
        latitude: getLatitude?.call(),
        longitude: getLongitude?.call(),
      );
    });
  }

  // Stop automatic updates
  void stopAutoUpdate() {
    _updateTimer?.cancel();
    _updateTimer = null;
  }

  // Update runner stats
  Future<void> _updateRunnerStats({
    required double distance,
    required double pace,
    double? latitude,
    double? longitude,
  }) async {
    if (_currentRace == null || _currentRunnerId == null) return;

    try {
      // Calculate elapsed time from race start time (central clock)
      final elapsedTime = _currentRace!.raceElapsedTime;

      await _firebaseService.updateRunnerStats(
        raceId: _currentRace!.raceId,
        runnerId: _currentRunnerId!,
        distance: distance,
        pace: pace,
        elapsedTime: elapsedTime, // Using central race clock
        latitude: latitude,
        longitude: longitude,
      );
    } catch (e) {
      debugPrint('Error updating runner stats: $e');
    }
  }

  // Leave the current race
  Future<void> leaveRace() async {
    if (_currentRace == null || _currentRunnerId == null) return;

    try {
      stopAutoUpdate();
      await _firebaseService.leaveRace(_currentRace!.raceId, _currentRunnerId!);
      _firebaseService.stopListening();

      _currentRace = null;
      _currentRunnerId = null;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to leave race: $e';
      notifyListeners();
    }
  }

  // End the race (mark as inactive)
  Future<void> endRace() async {
    if (_currentRace == null) return;

    try {
      stopAutoUpdate();
      await _firebaseService.endRace(_currentRace!.raceId);
      _firebaseService.stopListening();

      _currentRace = null;
      _currentRunnerId = null;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to end race: $e';
      notifyListeners();
    }
  }

  // Finish the race (update status to 'finished' for all participants)
  Future<void> finishRace() async {
    if (_currentRace == null) return;

    try {
      // Update race status to 'finished' - this will trigger all participants
      // to navigate to the results screen via their status listeners
      await _firebaseService.updateRaceStatus(_currentRace!.raceId, 'finished');
    } catch (e) {
      _errorMessage = 'Failed to finish race: $e';
      notifyListeners();
    }
  }

  // Start the race (only creator can do this)
  Future<void> startRace() async {
    if (_currentRace == null) return;

    try {
      // Set status to countdown
      await _firebaseService.updateRaceStatus(_currentRace!.raceId, 'countdown');

      // Wait for countdown
      await Future.delayed(Duration(seconds: AppConstants.countdownSeconds));

      // Set status to running and set race start time
      await _firebaseService.startRaceWithTimestamp(_currentRace!.raceId);
    } catch (e) {
      _errorMessage = 'Failed to start race: $e';
      notifyListeners();
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    _firebaseService.dispose();
    super.dispose();
  }
}
