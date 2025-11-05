import 'runner.dart';

class Race {
  final String raceId;
  final DateTime createdAt;
  final bool isActive;
  final Map<String, Runner> runners;
  final String status; // 'waiting', 'countdown', 'running', 'finished'
  final String creatorId; // ID of the race creator
  final DateTime? raceStartTime; // When the race actually started (status became 'running')

  Race({
    required this.raceId,
    required this.createdAt,
    required this.isActive,
    required this.runners,
    this.status = 'waiting',
    required this.creatorId,
    this.raceStartTime,
  });

  // Create Race from Firebase JSON
  factory Race.fromJson(String raceId, Map<dynamic, dynamic> json) {
    final runnersData = json['runners'] as Map<dynamic, dynamic>? ?? {};
    final runners = <String, Runner>{};

    runnersData.forEach((key, value) {
      if (value is Map) {
        runners[key as String] = Runner.fromJson(key as String, value);
      }
    });

    final raceStartTimeMs = json['race_start_time'] as int?;

    return Race(
      raceId: raceId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        json['created_at'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      ),
      isActive: json['is_active'] as bool? ?? true,
      runners: runners,
      status: json['status'] as String? ?? 'waiting',
      creatorId: json['creator_id'] as String? ?? '',
      raceStartTime: raceStartTimeMs != null
          ? DateTime.fromMillisecondsSinceEpoch(raceStartTimeMs)
          : null,
    );
  }

  // Convert Race to Firebase JSON
  Map<String, dynamic> toJson() {
    final runnersJson = <String, dynamic>{};
    runners.forEach((key, runner) {
      runnersJson[key] = runner.toJson();
    });

    return {
      'created_at': createdAt.millisecondsSinceEpoch,
      'is_active': isActive,
      'runners': runnersJson,
      'status': status,
      'creator_id': creatorId,
      if (raceStartTime != null) 'race_start_time': raceStartTime!.millisecondsSinceEpoch,
    };
  }

  // Get a list of all runners except a specific runner (useful for showing "other runners")
  List<Runner> getRunnersExcept(String runnerId) {
    return runners.entries
        .where((entry) => entry.key != runnerId)
        .map((entry) => entry.value)
        .toList();
  }

  // Get runner by ID
  Runner? getRunner(String runnerId) {
    return runners[runnerId];
  }

  // Get total number of runners
  int get runnerCount => runners.length;

  // Helper method to get central elapsed time
  int get raceElapsedTime {
    if (raceStartTime == null || status != 'running') return 0;
    return DateTime.now().difference(raceStartTime!).inSeconds;
  }

  // Helper method to get formatted elapsed time
  String get raceElapsedTimeFormatted {
    final elapsed = raceElapsedTime;
    final hours = elapsed ~/ 3600;
    final minutes = (elapsed % 3600) ~/ 60;
    final seconds = elapsed % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Create a copy with updated fields
  Race copyWith({
    String? raceId,
    DateTime? createdAt,
    bool? isActive,
    Map<String, Runner>? runners,
    String? status,
    String? creatorId,
    DateTime? raceStartTime,
  }) {
    return Race(
      raceId: raceId ?? this.raceId,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      runners: runners ?? this.runners,
      status: status ?? this.status,
      creatorId: creatorId ?? this.creatorId,
      raceStartTime: raceStartTime ?? this.raceStartTime,
    );
  }
}
