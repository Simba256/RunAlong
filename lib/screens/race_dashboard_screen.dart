import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:latlong2/latlong.dart';
import '../providers/location_provider.dart';
import '../providers/race_provider.dart';
import '../widgets/race_stats_header.dart';
import '../widgets/runner_stats_card.dart';
import '../widgets/race_map_widget.dart';
import 'race_summary_screen.dart';

class RaceDashboardScreen extends StatefulWidget {
  const RaceDashboardScreen({super.key});

  @override
  State<RaceDashboardScreen> createState() => _RaceDashboardScreenState();
}

class _RaceDashboardScreenState extends State<RaceDashboardScreen> {
  bool _isRunning = false;
  String? _previousStatus;
  bool _isNavigatingToResults = false;

  @override
  void initState() {
    super.initState();
    // Start tracking when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startRace();
    });
  }

  Future<void> _startRace() async {
    final locationProvider = context.read<LocationProvider>();
    final raceProvider = context.read<RaceProvider>();

    // Start location tracking
    await locationProvider.startTracking();

    // Start automatic Firebase updates
    raceProvider.startAutoUpdate(
      getDistance: () => locationProvider.distance,
      getPace: () => locationProvider.pace,
      getElapsedTime: () => locationProvider.elapsedTime,
      getLatitude: () => locationProvider.currentPosition?.latitude,
      getLongitude: () => locationProvider.currentPosition?.longitude,
    );

    setState(() {
      _isRunning = true;
    });
  }

  Future<void> _stopRace() async {
    final shouldStop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: const Color(0xFFFC4C02).withOpacity(0.3),
            width: 1,
          ),
        ),
        title: const Text(
          'End Race?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to end this race for everyone? All participants will see the results.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white60,
            ),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('End Race'),
          ),
        ],
      ),
    );

    if (shouldStop == true && mounted) {
      final locationProvider = context.read<LocationProvider>();
      final raceProvider = context.read<RaceProvider>();

      // Stop tracking
      locationProvider.stopTracking();
      raceProvider.stopAutoUpdate();

      // Finish the race for everyone (updates status to 'finished' in Firebase)
      await raceProvider.finishRace();

      // Reset location provider
      locationProvider.reset();

      // Note: Navigation to results screen will happen automatically
      // when the race status listener detects the 'finished' status
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RaceProvider>(
      builder: (context, raceProvider, child) {
        // Listen for race status changes and navigate to results when finished
        final currentStatus = raceProvider.currentRace?.status;

        if (currentStatus == 'finished' &&
            _previousStatus != 'finished' &&
            !_isNavigatingToResults) {
          // Race just finished, navigate to results
          _isNavigatingToResults = true;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              final locationProvider = context.read<LocationProvider>();

              // Stop tracking if still running
              locationProvider.stopTracking();
              raceProvider.stopAutoUpdate();

              // Get all runners for results
              final allRunners = [
                ...raceProvider.otherRunners,
                if (raceProvider.currentRunner != null) raceProvider.currentRunner!,
              ];
              final raceId = raceProvider.currentRace?.raceId ?? '';

              // Reset location provider
              locationProvider.reset();

              // Navigate to summary screen
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => RaceSummaryScreen(
                    runners: allRunners,
                    raceId: raceId,
                  ),
                ),
              );
            }
          });
        }

        _previousStatus = currentStatus;

        return WillPopScope(
          onWillPop: () async {
            await _stopRace();
            return false;
          },
          child: _buildScaffold(context),
        );
      },
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Consumer<RaceProvider>(
            builder: (context, raceProvider, _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Race'),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFC4C02).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFFC4C02),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          raceProvider.currentRace?.raceId ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            color: Color(0xFFFC4C02),
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(
                                text: raceProvider.currentRace?.raceId ?? '',
                              ),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Race ID copied!'),
                                backgroundColor: const Color(0xFFFC4C02),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          child: const Icon(Icons.copy, size: 14, color: Color(0xFFFC4C02)),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.stop_circle_outlined),
              color: const Color(0xFFFC4C02),
              onPressed: _stopRace,
              tooltip: 'Stop Race',
            ),
          ],
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1A1A1A),
                Color(0xFF0D0D0D),
              ],
            ),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Map widget
                  Consumer<LocationProvider>(
                    builder: (context, locationProvider, _) {
                      final currentPosition = locationProvider.currentPosition != null
                          ? LatLng(
                              locationProvider.currentPosition!.latitude,
                              locationProvider.currentPosition!.longitude,
                            )
                          : null;

                      return Container(
                        height: 300,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFFC4C02).withOpacity(0.3),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: RaceMapWidget(
                          currentPosition: currentPosition,
                          routePoints: locationProvider.routePoints,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // My stats header - only rebuilds when my stats change
                  Consumer2<LocationProvider, RaceProvider>(
                    builder: (context, locationProvider, raceProvider, _) {
                      // Use central race clock from Firebase instead of local timer
                      final raceTime = raceProvider.currentRace?.raceElapsedTimeFormatted ?? '00:00';

                      return RaceStatsHeader(
                        distance: locationProvider.distanceKm,
                        pace: locationProvider.paceFormatted,
                        elapsedTime: raceTime, // Central race clock for all participants
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // Other runners section - only rebuilds when runner list changes
                  Selector<RaceProvider, List<dynamic>>(
                    selector: (_, provider) {
                      // Sort runners by distance (highest first)
                      final sorted = List.from(provider.otherRunners);
                      sorted.sort((a, b) => b.distance.compareTo(a.distance));
                      return sorted;
                    },
                    builder: (_, otherRunners, __) {
                      if (otherRunners.isEmpty) {
                        return _buildEmptyState();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 4,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFC4C02),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Icon(
                                Icons.leaderboard,
                                size: 24,
                                color: Color(0xFFFC4C02),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Live Rankings (${otherRunners.length})',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...otherRunners.asMap().entries.map((entry) {
                            final index = entry.key;
                            final runner = entry.value;
                            final rank = index + 1;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildRankedRunnerCard(runner, rank),
                            );
                          }).toList(),
                        ],
                      );
                    },
                  ),

                  // Status indicator
                  if (!_isRunning) ...[
                    const SizedBox(height: 32),
                    const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFC4C02)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Center(
                      child: Text(
                        'Starting GPS tracking...',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white60,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
  }

  Widget _buildRankedRunnerCard(dynamic runner, int rank) {
    Color getRankColor(int rank) {
      switch (rank) {
        case 1:
          return const Color(0xFFFFD700); // Gold
        case 2:
          return const Color(0xFFC0C0C0); // Silver
        case 3:
          return const Color(0xFFCD7F32); // Bronze
        default:
          return const Color(0xFFFC4C02);
      }
    }

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: rank <= 3
                ? Border.all(
                    color: getRankColor(rank).withOpacity(0.5),
                    width: 2,
                  )
                : null,
          ),
          child: RunnerStatsCard(
            key: ValueKey(runner.id),
            runner: runner,
          ),
        ),
        // Rank badge
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: getRankColor(rank),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: getRankColor(rank).withOpacity(0.5),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Selector<RaceProvider, String>(
      selector: (_, provider) => provider.currentRace?.raceId ?? '',
      builder: (_, raceId, __) => Column(
        children: [
          const SizedBox(height: 40),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.person_search,
                  size: 64,
                  color: const Color(0xFFFC4C02).withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Waiting for others to join...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white60,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Share your race ID: $raceId',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Clean up is handled by the stop button
    super.dispose();
  }
}
