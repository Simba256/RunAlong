import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../models/runner.dart';

class RunnerStatsCard extends StatelessWidget {
  final Runner runner;

  const RunnerStatsCard({
    super.key,
    required this.runner,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white10,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Runner name and live indicator
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFFC4C02).withOpacity(0.2),
                  child: Text(
                    runner.name[0].toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFFC4C02),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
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
                      Text(
                        _getLastUpdateText(),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white38,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildLiveIndicator(),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 1,
              color: Colors.white10,
            ),
            const SizedBox(height: 12),

            // Stats row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn(
                  icon: Icons.straighten,
                  label: 'Distance',
                  value: '${runner.distanceKm} km',
                  color: const Color(0xFFFC4C02),
                ),
                _buildVerticalDivider(),
                _buildStatColumn(
                  icon: Icons.speed,
                  label: 'Pace',
                  value: '${runner.paceFormatted}\nmin/km',
                  color: const Color(0xFFFC4C02),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white38,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            height: 1.2,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 60,
      width: 1,
      color: Colors.white10,
    );
  }

  Widget _buildLiveIndicator() {
    final isRecent = DateTime.now().difference(runner.lastUpdate).inSeconds < AppConstants.liveIndicatorTimeout;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isRecent
            ? const Color(0xFF4CAF50).withOpacity(0.2)
            : Colors.white10,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isRecent ? const Color(0xFF4CAF50) : Colors.white24,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isRecent ? const Color(0xFF4CAF50) : Colors.white38,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            isRecent ? 'Live' : 'Idle',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isRecent ? const Color(0xFF4CAF50) : Colors.white38,
            ),
          ),
        ],
      ),
    );
  }

  String _getLastUpdateText() {
    final diff = DateTime.now().difference(runner.lastUpdate);

    if (diff.inSeconds < AppConstants.liveIndicatorTimeout) {
      return 'Just now';
    } else if (diff.inSeconds < 60) {
      return '${diff.inSeconds}s ago';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else {
      return '${diff.inHours}h ago';
    }
  }
}
