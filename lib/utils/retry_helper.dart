import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';

/// Helper class for retrying failed operations with exponential backoff
class RetryHelper {
  /// Executes an async operation with retry logic and exponential backoff.
  ///
  /// - [operation]: The async function to execute
  /// - [maxAttempts]: Maximum number of retry attempts (default from AppConstants)
  /// - [initialDelayMs]: Initial delay before first retry in milliseconds
  /// - [shouldRetry]: Optional function to determine if error should trigger retry
  ///
  /// Returns the result of the operation if successful.
  /// Throws the last encountered exception if all retries fail.
  static Future<T> retry<T>({
    required Future<T> Function() operation,
    int? maxAttempts,
    int? initialDelayMs,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    final attempts = maxAttempts ?? AppConstants.maxRetryAttempts;
    final initialDelay = initialDelayMs ?? AppConstants.initialRetryDelayMs;

    int currentAttempt = 0;
    dynamic lastError;

    while (currentAttempt < attempts) {
      try {
        return await operation();
      } catch (error) {
        lastError = error;
        currentAttempt++;

        // Check if we should retry this error
        if (shouldRetry != null && !shouldRetry(error)) {
          debugPrint('Error not retryable: $error');
          rethrow;
        }

        // If this was the last attempt, throw the error
        if (currentAttempt >= attempts) {
          debugPrint('All retry attempts exhausted for operation');
          rethrow;
        }

        // Calculate exponential backoff delay: initialDelay * 2^(attempt-1)
        final delayMs = initialDelay * pow(2, currentAttempt - 1).toInt();
        debugPrint(
          'Retry attempt $currentAttempt/$attempts after ${delayMs}ms delay. Error: $error',
        );

        // Wait before retrying
        await Future.delayed(Duration(milliseconds: delayMs));
      }
    }

    // This should never be reached, but just in case
    throw lastError ?? Exception('Retry failed with unknown error');
  }

  /// Determines if an error is network-related and should be retried
  static bool isNetworkError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('network') ||
        errorString.contains('connection') ||
        errorString.contains('timeout') ||
        errorString.contains('socket') ||
        errorString.contains('failed host lookup');
  }

  /// Determines if an error is a Firebase-related error that should be retried
  static bool isRetryableFirebaseError(dynamic error) {
    if (isNetworkError(error)) return true;

    final errorString = error.toString().toLowerCase();
    return errorString.contains('unavailable') ||
        errorString.contains('deadline exceeded') ||
        errorString.contains('cancelled') ||
        errorString.contains('temporarily unavailable');
  }

  /// Executes operation with timeout
  static Future<T> withTimeout<T>({
    required Future<T> Function() operation,
    Duration? timeout,
  }) async {
    final timeoutDuration = timeout ??
        Duration(seconds: AppConstants.firebaseOperationTimeout);

    try {
      return await operation().timeout(
        timeoutDuration,
        onTimeout: () {
          throw TimeoutException(
            'Operation timed out after ${timeoutDuration.inSeconds} seconds',
          );
        },
      );
    } catch (e) {
      debugPrint('Operation failed or timed out: $e');
      rethrow;
    }
  }

  /// Combines retry logic with timeout
  static Future<T> retryWithTimeout<T>({
    required Future<T> Function() operation,
    int? maxAttempts,
    int? initialDelayMs,
    Duration? timeout,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    return retry<T>(
      operation: () => withTimeout<T>(
        operation: operation,
        timeout: timeout,
      ),
      maxAttempts: maxAttempts,
      initialDelayMs: initialDelayMs,
      shouldRetry: shouldRetry,
    );
  }
}

/// Exception thrown when an operation fails after all retry attempts
class RetryExhaustedException implements Exception {
  final String message;
  final dynamic lastError;
  final int attempts;

  RetryExhaustedException({
    required this.message,
    required this.lastError,
    required this.attempts,
  });

  @override
  String toString() => 'RetryExhaustedException: $message (after $attempts attempts). Last error: $lastError';
}

/// Exception for network-related errors
class NetworkException implements Exception {
  final String message;
  final dynamic originalError;

  NetworkException(this.message, [this.originalError]);

  @override
  String toString() => 'NetworkException: $message${originalError != null ? ' ($originalError)' : ''}';
}
