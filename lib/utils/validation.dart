import '../constants/app_constants.dart';

/// Validation utilities for user inputs
class Validation {
  // Prevent instantiation
  Validation._();

  /// Validates a runner name
  ///
  /// Returns null if valid, error message otherwise
  static String? validateRunnerName(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'Name cannot be empty';
    }

    final trimmedName = name.trim();

    if (trimmedName.length < AppConstants.minRunnerNameLength) {
      return 'Name must be at least ${AppConstants.minRunnerNameLength} character';
    }

    if (trimmedName.length > AppConstants.maxRunnerNameLength) {
      return 'Name must be at most ${AppConstants.maxRunnerNameLength} characters';
    }

    // Check for valid characters (letters, numbers, spaces, basic punctuation)
    final validNameRegex = RegExp(r'^[a-zA-Z0-9\s\-_.]+$');
    if (!validNameRegex.hasMatch(trimmedName)) {
      return 'Name can only contain letters, numbers, spaces, hyphens, underscores, and periods';
    }

    return null; // Valid
  }

  /// Validates a race ID
  ///
  /// Returns null if valid, error message otherwise
  static String? validateRaceId(String? raceId) {
    if (raceId == null || raceId.trim().isEmpty) {
      return 'Race ID cannot be empty';
    }

    final trimmedId = raceId.trim().toUpperCase();

    if (trimmedId.length != AppConstants.raceIdLength) {
      return 'Race ID must be exactly ${AppConstants.raceIdLength} characters';
    }

    // Check if all characters are valid (from raceIdChars)
    for (var char in trimmedId.split('')) {
      if (!AppConstants.raceIdChars.contains(char)) {
        return 'Race ID contains invalid characters';
      }
    }

    return null; // Valid
  }

  /// Sanitizes runner name by trimming whitespace
  static String sanitizeRunnerName(String name) {
    return name.trim();
  }

  /// Sanitizes race ID by converting to uppercase and trimming
  static String sanitizeRaceId(String raceId) {
    return raceId.trim().toUpperCase();
  }

  /// Checks if a string is a valid positive number
  static bool isValidPositiveNumber(String? value) {
    if (value == null || value.isEmpty) return false;
    final number = double.tryParse(value);
    return number != null && number > 0;
  }

  /// Validates distance value
  static String? validateDistance(double distance) {
    if (distance < 0) {
      return 'Distance cannot be negative';
    }

    if (distance > AppConstants.maxRaceDistance) {
      return 'Distance exceeds maximum allowed (${AppConstants.maxRaceDistance / 1000}km)';
    }

    return null; // Valid
  }

  /// Validates pace value
  static String? validatePace(double pace) {
    if (pace < 0) {
      return 'Pace cannot be negative';
    }

    if (pace > 0 && pace < AppConstants.minReasonablePace) {
      return 'Pace is unrealistically fast';
    }

    if (pace > AppConstants.maxReasonablePace) {
      return 'Pace exceeds maximum allowed';
    }

    return null; // Valid
  }

  /// Validates coordinates
  static String? validateCoordinates(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) {
      return 'Coordinates cannot be null';
    }

    if (latitude < AppConstants.minLatitude || latitude > AppConstants.maxLatitude) {
      return 'Invalid latitude: must be between -90 and 90';
    }

    if (longitude < AppConstants.minLongitude || longitude > AppConstants.maxLongitude) {
      return 'Invalid longitude: must be between -180 and 180';
    }

    return null; // Valid
  }

  /// Checks if email format is valid (for future authentication)
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Validates email (returns error message or null)
  static String? validateEmail(String? email) {
    if (email == null || email.trim().isEmpty) {
      return 'Email cannot be empty';
    }

    if (!isValidEmail(email.trim())) {
      return 'Please enter a valid email address';
    }

    return null; // Valid
  }
}
