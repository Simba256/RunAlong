/// Application-wide constants for RunAlong
///
/// This file contains all magic numbers and configuration values used throughout
/// the app. Centralizing these values makes them easier to adjust and maintain.
class AppConstants {
  // Prevent instantiation
  AppConstants._();

  // ============================================================================
  // LOCATION TRACKING CONSTANTS
  // ============================================================================

  /// Minimum movement distance (in meters) to be considered significant movement.
  /// Values below this are filtered out to avoid GPS jitter/noise.
  ///
  /// Lower values = more responsive tracking but more GPS noise
  /// Higher values = smoother but less responsive
  static const double minSignificantMovement = 0.5; // meters

  /// Number of speed samples to keep for rolling average pace calculation.
  /// More samples = smoother pace but slower to react to speed changes.
  ///
  /// At ~1 sample per second: 30 samples ≈ 30 seconds of data
  static const int speedSampleSize = 30;

  /// Distance filter for location updates (0 = continuous updates).
  /// Setting to 0 means we get updates as frequently as possible.
  static const int locationUpdateDistanceFilter = 0; // meters

  /// Maximum reasonable running distance for a single race (in meters).
  /// Used for validation to prevent data manipulation.
  ///
  /// 100km = ultramarathon distance, covers 99.9% of use cases
  static const double maxRaceDistance = 100000.0; // 100 km

  /// Maximum reasonable pace (in min/km).
  /// Used for validation to prevent unrealistic slow paces.
  ///
  /// 60 min/km = 1 hour per kilometer = very slow walking
  static const double maxReasonablePace = 60.0; // min/km

  /// Minimum reasonable pace (in min/km).
  /// Elite marathon runners: ~2:50 min/km
  /// World record pace: ~2:52 min/km
  static const double minReasonablePace = 2.0; // min/km

  // ============================================================================
  // FIREBASE SYNC CONSTANTS
  // ============================================================================

  /// How often to sync runner stats to Firebase (during active race).
  /// Lower values = more real-time but more bandwidth/battery usage.
  static const Duration statsUpdateInterval = Duration(seconds: 1);

  /// Minimum distance change (in meters) to trigger a Firebase update notification.
  /// Used to avoid notifying UI listeners for insignificant changes.
  static const double minDistanceChange = 10.0; // meters

  /// Minimum pace change (in min/km) to trigger a Firebase update notification.
  static const double minPaceChange = 0.1; // min/km

  /// How long (in seconds) before a runner's data is considered "stale".
  /// If last_update is older than this, show "Idle" status instead of "Live".
  static const int liveIndicatorTimeout = 10; // seconds

  // ============================================================================
  // RACE CONSTANTS
  // ============================================================================

  /// Characters used for generating race IDs.
  /// Excludes similar-looking characters (I, O, 0, 1) to avoid confusion.
  static const String raceIdChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  /// Length of race ID codes.
  /// 6 characters from 33-char alphabet = 33^6 ≈ 1.3 billion combinations
  static const int raceIdLength = 6;

  /// Countdown duration before race starts (in seconds).
  static const int countdownSeconds = 3;

  /// Minimum number of runners required to start a race.
  static const int minRunnersToStart = 2;

  /// Maximum race duration (in seconds).
  /// 24 hours should be enough for any reasonable race including ultramarathons.
  static const int maxRaceDuration = 86400; // 24 hours

  // ============================================================================
  // UI CONSTANTS
  // ============================================================================

  /// Maximum number of route points to keep in memory for map display.
  /// Prevents memory issues during very long races.
  ///
  /// At 1 point per second: 1000 points ≈ 16 minutes of running
  static const int maxRoutePoints = 1000;

  /// Maximum length for runner names.
  static const int maxRunnerNameLength = 50;

  /// Minimum length for runner names.
  static const int minRunnerNameLength = 1;

  // ============================================================================
  // MAP CONSTANTS
  // ============================================================================

  /// Default map zoom level.
  static const double defaultMapZoom = 15.0;

  /// Padding around route when auto-fitting map bounds (in pixels).
  static const double mapRoutePadding = 50.0;

  /// Width of the route polyline on the map (in pixels).
  static const double routePolylineWidth = 4.0;

  /// OpenStreetMap tile server URL.
  static const String osmTileServerUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  // ============================================================================
  // COLOR CONSTANTS
  // ============================================================================

  /// Primary brand color (Strava orange).
  static const int primaryColorValue = 0xFFFC4C02;

  /// Background color (almost black).
  static const int backgroundColorValue = 0xFF0D0D0D;

  /// Surface color (dark gray).
  static const int surfaceColorValue = 0xFF1A1A1A;

  /// Route line color on map.
  static const int routeLineColorValue = 0xFFFC4C02;

  /// Rank badge colors.
  static const int goldColorValue = 0xFFFFD700;
  static const int silverColorValue = 0xFFC0C0C0;
  static const int bronzeColorValue = 0xFFCD7F32;

  // ============================================================================
  // ANIMATION CONSTANTS
  // ============================================================================

  /// Duration for standard UI animations.
  static const Duration standardAnimationDuration = Duration(milliseconds: 300);

  /// Duration for countdown number changes.
  static const Duration countdownAnimationDuration = Duration(milliseconds: 500);

  // ============================================================================
  // ERROR/RETRY CONSTANTS
  // ============================================================================

  /// Maximum number of retry attempts for failed Firebase operations.
  static const int maxRetryAttempts = 3;

  /// Initial delay for exponential backoff retry (in milliseconds).
  /// Subsequent retries: 2000ms, 4000ms, 8000ms
  static const int initialRetryDelayMs = 2000;

  /// Timeout for Firebase operations (in seconds).
  static const int firebaseOperationTimeout = 10;

  // ============================================================================
  // VALIDATION CONSTANTS
  // ============================================================================

  /// Latitude valid range.
  static const double minLatitude = -90.0;
  static const double maxLatitude = 90.0;

  /// Longitude valid range.
  static const double minLongitude = -180.0;
  static const double maxLongitude = 180.0;

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Check if a distance value is valid.
  static bool isValidDistance(double distance) {
    return distance >= 0 && distance <= maxRaceDistance;
  }

  /// Check if a pace value is valid.
  static bool isValidPace(double pace) {
    return pace >= 0 && pace <= maxReasonablePace;
  }

  /// Check if elapsed time is valid.
  static bool isValidElapsedTime(int seconds) {
    return seconds >= 0 && seconds <= maxRaceDuration;
  }

  /// Check if coordinates are valid.
  static bool isValidCoordinates(double latitude, double longitude) {
    return latitude >= minLatitude &&
        latitude <= maxLatitude &&
        longitude >= minLongitude &&
        longitude <= maxLongitude;
  }

  /// Check if runner name is valid.
  static bool isValidRunnerName(String name) {
    return name.trim().isNotEmpty &&
        name.length >= minRunnerNameLength &&
        name.length <= maxRunnerNameLength;
  }
}
