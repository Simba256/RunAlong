import 'package:flutter/material.dart';
import '../models/runner.dart';

class RaceSummaryScreen extends StatelessWidget {
  final List<Runner> runners;
  final String raceId;

  const RaceSummaryScreen({
    super.key,
    required this.runners,
    required this.raceId,
  });

  List<Runner> get _rankedRunners {
    final sorted = List<Runner>.from(runners);
    sorted.sort((a, b) => b.distance.compareTo(a.distance));
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.popUntil(context, (route) => route.isFirst);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Race Complete'),
          automaticallyImplyLeading: false,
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
          child: SafeArea(
            child: Column(
              children: [
                // Trophy/Completion Icon
                Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFC4C02).withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFFC4C02),
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.emoji_events,
                          size: 80,
                          color: Color(0xFFFC4C02),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Race Complete!',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Race ID: $raceId',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white38,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Race Duration Display (Central Clock)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFC4C02).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFFC4C02),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.timer,
                              color: Color(0xFFFC4C02),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Race Duration: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              runners.isNotEmpty ? runners.first.elapsedTimeFormatted : '00:00',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Leaderboard
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFC4C02).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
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
                              const Text(
                                'Final Rankings',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _rankedRunners.length,
                            itemBuilder: (context, index) {
                              final runner = _rankedRunners[index];
                              final rank = index + 1;
                              
                              return _buildRunnerCard(runner, rank);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Back to Home Button
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFC4C02),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 8,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.home, size: 24),
                          SizedBox(width: 12),
                          Text(
                            'Back to Home',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRunnerCard(Runner runner, int rank) {
    Color getRankColor(int rank) {
      switch (rank) {
        case 1:
          return const Color(0xFFFFD700); // Gold
        case 2:
          return const Color(0xFFC0C0C0); // Silver
        case 3:
          return const Color(0xFFCD7F32); // Bronze
        default:
          return Colors.white38;
      }
    }

    IconData getRankIcon(int rank) {
      switch (rank) {
        case 1:
          return Icons.emoji_events;
        case 2:
          return Icons.workspace_premium;
        case 3:
          return Icons.military_tech;
        default:
          return Icons.person;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: rank <= 3
            ? getRankColor(rank).withOpacity(0.05)
            : const Color(0xFF0D0D0D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: rank <= 3 ? getRankColor(rank).withOpacity(0.3) : Colors.white10,
          width: rank == 1 ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Rank Badge
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: getRankColor(rank).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: getRankColor(rank),
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  getRankIcon(rank),
                  color: getRankColor(rank),
                  size: rank <= 3 ? 24 : 20,
                ),
                Text(
                  '#$rank',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: getRankColor(rank),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Runner Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  runner.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.straighten,
                      size: 16,
                      color: Color(0xFFFC4C02),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${runner.distanceKm} km',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.speed,
                      size: 16,
                      color: Colors.white60,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${runner.paceFormatted} min/km',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
