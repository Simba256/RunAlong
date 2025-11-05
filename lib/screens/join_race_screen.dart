import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/location_provider.dart';
import '../providers/race_provider.dart';
import '../utils/validation.dart';
import 'waiting_room_screen.dart';

class JoinRaceScreen extends StatefulWidget {
  const JoinRaceScreen({super.key});

  @override
  State<JoinRaceScreen> createState() => _JoinRaceScreenState();
}

class _JoinRaceScreenState extends State<JoinRaceScreen> {
  final _nameController = TextEditingController();
  final _raceIdController = TextEditingController();
  bool _isJoining = false;

  @override
  void dispose() {
    _nameController.dispose();
    _raceIdController.dispose();
    super.dispose();
  }

  Future<void> _joinRace() async {
    final name = Validation.sanitizeRunnerName(_nameController.text);
    final raceId = Validation.sanitizeRaceId(_raceIdController.text);

    // Validate runner name
    final nameError = Validation.validateRunnerName(name);
    if (nameError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(nameError)),
      );
      return;
    }

    // Validate race ID
    final raceIdError = Validation.validateRaceId(raceId);
    if (raceIdError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(raceIdError)),
      );
      return;
    }

    setState(() {
      _isJoining = true;
    });

    final raceProvider = context.read<RaceProvider>();
    final locationProvider = context.read<LocationProvider>();

    // Request location permissions first
    final hasPermission = await locationProvider.requestPermissions();
    if (!hasPermission) {
      if (mounted) {
        setState(() {
          _isJoining = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Location permission is required to track your run. Please enable it in Settings.'),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Open Settings',
              textColor: const Color(0xFFFC4C02),
              onPressed: () async {
                await locationProvider.requestPermissions();
              },
            ),
          ),
        );
      }
      return;
    }

    // Join race
    final success = await raceProvider.joinRace(raceId, name);

    if (mounted) {
      setState(() {
        _isJoining = false;
      });

      if (success) {
        // Navigate to waiting room
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const WaitingRoomScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              raceProvider.errorMessage ?? 'Failed to join race',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Race'),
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
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFC4C02).withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFC4C02),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.group,
                    size: 64,
                    color: Color(0xFFFC4C02),
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Join a race',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Enter the race ID shared by your friend',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white60,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                TextField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Your Name',
                    labelStyle: const TextStyle(color: Colors.white60),
                    hintText: 'e.g., Jordan',
                    hintStyle: const TextStyle(color: Colors.white30),
                    prefixIcon: const Icon(Icons.person, color: Color(0xFFFC4C02)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFFC4C02), width: 2),
                    ),
                    filled: true,
                    fillColor: const Color(0xFF1A1A1A),
                  ),
                  textCapitalization: TextCapitalization.words,
                  enabled: !_isJoining,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _raceIdController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Race ID',
                    labelStyle: const TextStyle(color: Colors.white60),
                    hintText: 'e.g., ABC123',
                    hintStyle: const TextStyle(color: Colors.white30),
                    prefixIcon: const Icon(Icons.tag, color: Color(0xFFFC4C02)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFFC4C02), width: 2),
                    ),
                    filled: true,
                    fillColor: const Color(0xFF1A1A1A),
                  ),
                  textCapitalization: TextCapitalization.characters,
                  enabled: !_isJoining,
                  onChanged: (value) {
                    // Auto-uppercase as user types
                    final upperValue = value.toUpperCase();
                    if (value != upperValue) {
                      _raceIdController.value = _raceIdController.value.copyWith(
                        text: upperValue,
                        selection: TextSelection.collapsed(offset: upperValue.length),
                      );
                    }
                  },
                ),
                const SizedBox(height: 32),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isJoining ? null : _joinRace,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFC4C02),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFFC4C02).withOpacity(0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 8,
                    ),
                    child: _isJoining
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Join Race',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}
