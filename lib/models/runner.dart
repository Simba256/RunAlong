class Runner {
  final String id;
  final String name;
  final double distance; // in meters
  final double pace; // in min/km
  final int elapsedTime; // in seconds
  final DateTime lastUpdate;
  final double? latitude;
  final double? longitude;

  Runner({
    required this.id,
    required this.name,
    required this.distance,
    required this.pace,
    required this.elapsedTime,
    required this.lastUpdate,
    this.latitude,
    this.longitude,
  });

  // Create Runner from Firebase JSON
  factory Runner.fromJson(String id, Map<dynamic, dynamic> json) {
    return Runner(
      id: id,
      name: json['name'] as String? ?? 'Unknown',
      distance: (json['distance'] as num?)?.toDouble() ?? 0.0,
      pace: (json['pace'] as num?)?.toDouble() ?? 0.0,
      elapsedTime: json['elapsed_time'] as int? ?? 0,
      lastUpdate: DateTime.fromMillisecondsSinceEpoch(
        json['last_update'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      ),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  // Convert Runner to Firebase JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'distance': distance,
      'pace': pace,
      'elapsed_time': elapsedTime,
      'last_update': lastUpdate.millisecondsSinceEpoch,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }

  // Helper getters for formatted display
  String get distanceKm => (distance / 1000).toStringAsFixed(2);

  String get paceFormatted {
    if (pace == 0) return '--:--';
    final minutes = pace.floor();
    final seconds = ((pace - minutes) * 60).round();
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get elapsedTimeFormatted {
    final hours = elapsedTime ~/ 3600;
    final minutes = (elapsedTime % 3600) ~/ 60;
    final seconds = elapsedTime % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Create a copy with updated fields
  Runner copyWith({
    String? id,
    String? name,
    double? distance,
    double? pace,
    int? elapsedTime,
    DateTime? lastUpdate,
    double? latitude,
    double? longitude,
  }) {
    return Runner(
      id: id ?? this.id,
      name: name ?? this.name,
      distance: distance ?? this.distance,
      pace: pace ?? this.pace,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
