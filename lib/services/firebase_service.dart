import 'dart:async';
import 'dart:math';
import 'package:firebase_database/firebase_database.dart';
import '../constants/app_constants.dart';
import '../models/race.dart';
import '../models/runner.dart';

class FirebaseService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  StreamSubscription<DatabaseEvent>? _raceSubscription;

  // Generate a random race ID
  String generateRaceId() {
    final random = Random();
    return List.generate(
      AppConstants.raceIdLength,
      (index) => AppConstants.raceIdChars[random.nextInt(AppConstants.raceIdChars.length)],
    ).join();
  }

  // Generate a random runner ID
  String generateRunnerId() {
    return 'runner_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
  }

  // Create a new race
  Future<String> createRace(String runnerId, String runnerName) async {
    final raceId = generateRaceId();
    final raceRef = _database.ref('races/$raceId');

    final runner = Runner(
      id: runnerId,
      name: runnerName,
      distance: 0.0,
      pace: 0.0,
      elapsedTime: 0,
      lastUpdate: DateTime.now(),
    );

    final raceData = {
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'is_active': true,
      'status': 'waiting',
      'creator_id': runnerId,
      'runners': {
        runnerId: runner.toJson(),
      },
    };

    await raceRef.set(raceData);
    return raceId;
  }

  // Join an existing race
  Future<bool> joinRace(String raceId, String runnerId, String runnerName) async {
    final raceRef = _database.ref('races/$raceId');

    // Check if race exists
    final snapshot = await raceRef.get();
    if (!snapshot.exists) {
      return false;
    }

    // Check if race is active
    final raceData = snapshot.value as Map<dynamic, dynamic>;
    if (raceData['is_active'] != true) {
      return false;
    }

    // Add runner to race
    final runner = Runner(
      id: runnerId,
      name: runnerName,
      distance: 0.0,
      pace: 0.0,
      elapsedTime: 0,
      lastUpdate: DateTime.now(),
    );

    await raceRef.child('runners/$runnerId').set(runner.toJson());
    return true;
  }

  // Update runner stats
  Future<void> updateRunnerStats({
    required String raceId,
    required String runnerId,
    required double distance,
    required double pace,
    required int elapsedTime,
    double? latitude,
    double? longitude,
  }) async {
    final runnerRef = _database.ref('races/$raceId/runners/$runnerId');

    final updates = {
      'distance': distance,
      'pace': pace,
      'elapsed_time': elapsedTime,
      'last_update': DateTime.now().millisecondsSinceEpoch,
    };

    if (latitude != null && longitude != null) {
      updates['latitude'] = latitude;
      updates['longitude'] = longitude;
    }

    await runnerRef.update(updates);
  }

  // Listen to race updates
  Race? _lastRace;

  void listenToRace(String raceId, Function(Race race) onRaceUpdate) {
    final raceRef = _database.ref('races/$raceId');

    _raceSubscription = raceRef.onValue.listen((event) {
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        final race = Race.fromJson(raceId, data);

        // Only trigger update if race data actually changed significantly
        if (_shouldUpdateRace(_lastRace, race)) {
          _lastRace = race;
          onRaceUpdate(race);
        }
      }
    });
  }

  // Check if race data changed enough to warrant an update
  bool _shouldUpdateRace(Race? oldRace, Race newRace) {
    if (oldRace == null) return true;
    if (oldRace.status != newRace.status) return true;
    if (oldRace.runners.length != newRace.runners.length) return true;

    // Check if any runner's data changed significantly
    for (var entry in newRace.runners.entries) {
      final oldRunner = oldRace.runners[entry.key];
      final newRunner = entry.value;

      if (oldRunner == null) return true;
      if ((newRunner.distance - oldRunner.distance).abs() > AppConstants.minDistanceChange) return true;
      if ((newRunner.elapsedTime - oldRunner.elapsedTime).abs() > 0) return true;
      if ((newRunner.pace - oldRunner.pace).abs() > AppConstants.minPaceChange) return true;
    }

    return false;
  }

  // Stop listening to race updates
  void stopListening() {
    _raceSubscription?.cancel();
    _raceSubscription = null;
  }

  // Leave race (remove runner from race)
  Future<void> leaveRace(String raceId, String runnerId) async {
    final runnerRef = _database.ref('races/$raceId/runners/$runnerId');
    await runnerRef.remove();

    // Check if this was the last runner
    final raceRef = _database.ref('races/$raceId');
    final snapshot = await raceRef.get();

    if (snapshot.exists) {
      final data = snapshot.value as Map<dynamic, dynamic>;
      final runners = data['runners'] as Map<dynamic, dynamic>?;

      // If no runners left, mark race as inactive
      if (runners == null || runners.isEmpty) {
        await raceRef.update({'is_active': false});
      }
    }
  }

  // End race (mark as inactive)
  Future<void> endRace(String raceId) async {
    final raceRef = _database.ref('races/$raceId');
    await raceRef.update({'is_active': false});
  }

  // Check if race exists
  Future<bool> raceExists(String raceId) async {
    final raceRef = _database.ref('races/$raceId');
    final snapshot = await raceRef.get();
    return snapshot.exists;
  }

  // Get race once (without listening)
  Future<Race?> getRace(String raceId) async {
    final raceRef = _database.ref('races/$raceId');
    final snapshot = await raceRef.get();

    if (!snapshot.exists) return null;

    final data = snapshot.value as Map<dynamic, dynamic>;
    return Race.fromJson(raceId, data);
  }

  // Update race status
  Future<void> updateRaceStatus(String raceId, String status) async {
    await _database.ref('races/$raceId/status').set(status);
  }

  // Start race with timestamp (sets status to 'running' and records start time)
  Future<void> startRaceWithTimestamp(String raceId) async {
    final raceRef = _database.ref('races/$raceId');
    await raceRef.update({
      'status': 'running',
      'race_start_time': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // Dispose resources
  void dispose() {
    stopListening();
  }
}
