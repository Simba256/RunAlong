import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../providers/race_provider.dart';
import 'race_dashboard_screen.dart';

class WaitingRoomScreen extends StatefulWidget {
  const WaitingRoomScreen({super.key});

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  int? _countdown;

  @override
  void initState() {
    super.initState();
    // Listen for race status changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _listenToRaceStatus();
    });
  }

  void _listenToRaceStatus() {
    final raceProvider = context.read<RaceProvider>();
    raceProvider.addListener(_handleRaceStatusChange);
  }

  void _handleRaceStatusChange() {
    final raceProvider = context.read<RaceProvider>();
    final status = raceProvider.currentRace?.status;

    if (status == 'countdown' && _countdown == null) {
      _startCountdown();
    } else if (status == 'running' && mounted) {
      // Navigate to race dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const RaceDashboardScreen(),
        ),
      );
    }
  }

  Future<void> _startCountdown() async {
    for (int i = 3; i > 0; i--) {
      if (mounted) {
        setState(() {
          _countdown = i;
        });
        await Future.delayed(const Duration(seconds: 1));
      }
    }
    
    if (mounted) {
      setState(() {
        _countdown = 0;
      });
    }
  }

  Future<void> _startRace() async {
    final raceProvider = context.read<RaceProvider>();
    await raceProvider.startRace();
  }

  @override
  void dispose() {
    final raceProvider = context.read<RaceProvider>();
    raceProvider.removeListener(_handleRaceStatusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldLeave = await showDialog<bool>(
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
              'Leave Race?',
              style: TextStyle(color: Colors.white),
            ),
            content: const Text(
              'Are you sure you want to leave this race?',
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
                child: const Text('Leave'),
              ),
            ],
          ),
        );

        if (shouldLeave == true && mounted) {
          final raceProvider = context.read<RaceProvider>();
          await raceProvider.leaveRace();
          return true;
        }
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Waiting Room'),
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
          child: Consumer<RaceProvider>(
            builder: (context, raceProvider, _) {
              final race = raceProvider.currentRace;
              final isCreator = raceProvider.currentRunnerId == race?.creatorId;
              final runners = race?.runners.values.toList() ?? [];

              // Show countdown overlay
              if (_countdown != null && _countdown! > 0) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Race Starting In',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 40),
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFC4C02).withOpacity(0.2),
                          border: Border.all(
                            color: const Color(0xFFFC4C02),
                            width: 4,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$_countdown',
                            style: const TextStyle(
                              fontSize: 120,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFC4C02),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Race ID Card
                      Container(
                        padding: const EdgeInsets.all(24),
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
                            const Text(
                              'Race Code',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      race?.raceId ?? '',
                                      style: const TextStyle(
                                        fontSize: 42,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFFC4C02),
                                        letterSpacing: 6,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.copy, color: Color(0xFFFC4C02)),
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: race?.raceId ?? ''),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text('Race code copied!'),
                                        backgroundColor: const Color(0xFFFC4C02),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Share this code with your friends',
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Runners list header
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
                            Icons.people,
                            size: 24,
                            color: Color(0xFFFC4C02),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Runners (${runners.length})',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Runners list
                      Expanded(
                        child: ListView.builder(
                          itemCount: runners.length,
                          itemBuilder: (context, index) {
                            final runner = runners[index];
                            final isCurrentUser = runner.id == raceProvider.currentRunnerId;
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A1A1A),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isCurrentUser 
                                      ? const Color(0xFFFC4C02).withOpacity(0.5)
                                      : Colors.white10,
                                  width: 1,
                                ),
                              ),
                              child: Row(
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
                                    child: Text(
                                      runner.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  if (runner.id == race?.creatorId)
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
                                      child: const Text(
                                        'Host',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFFC4C02),
                                        ),
                                      ),
                                    ),
                                  if (isCurrentUser && runner.id != race?.creatorId)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white10,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'You',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white60,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Start Race button (only for creator)
                      if (isCreator)
                        SizedBox(
                          height: 64,
                          child: ElevatedButton(
                            onPressed: runners.length >= AppConstants.minRunnersToStart ? _startRace : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFC4C02),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.white10,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 8,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.play_arrow, size: 32),
                                const SizedBox(width: 12),
                                Text(
                                  runners.length >= AppConstants.minRunnersToStart
                                      ? 'Start Race'
                                      : 'Waiting for runners...',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Container(
                          height: 64,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A1A),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFFC4C02).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Color(0xFFFC4C02),
                                  ),
                                ),
                              ),
                              SizedBox(width: 16),
                              Text(
                                'Waiting for host to start race...',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white60,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
