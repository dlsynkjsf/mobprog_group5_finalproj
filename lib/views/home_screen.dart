import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/game_models.dart';
import '../models/user_progress.dart';
import '../services/user_progress_service.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SettingsModel _settings = SettingsModel();
  final UserProgressService _progressService = UserProgressService();
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = FirebaseAuth.instance.currentUser;
    _ensureProfile();
  }

  Future<void> _ensureProfile() async {
    final uid = _currentUser?.uid;
    if (uid == null) return;
    await _progressService.ensureProfile(uid);
  }

  void _updateSettings(SettingsModel newSettings) {
    setState(() => _settings = newSettings);
  }

  @override
  Widget build(BuildContext context) {
    final user = _currentUser;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.grey.shade100,
        elevation: 0,
        title: Text(
          'TermGuessr',
          style: GoogleFonts.paytoneOne(
            fontSize: 28,
            color: const Color(0xFF2C3E50),
            letterSpacing: 1,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Color(0xFF2C3E50)),
            tooltip: 'Sign out',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Background decorative tiles
          ..._buildDecorativeTiles(),

          // Main content
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // User Progress Card
                  if (user != null)
                    StreamBuilder<UserProgress>(
                      stream: _progressService.progressStream(user.uid),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Padding(
                            padding: EdgeInsets.only(bottom: 24),
                            child: CircularProgressIndicator(
                              color: Color(0xFF4CAF50),
                            ),
                          );
                        }
                        final progress = snapshot.data!;
                        return _ProgressOverview(
                          progress: progress,
                          email: user.email ?? user.uid,
                        );
                      },
                    ),
                  if (user == null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Text(
                        'No user found. Please sign in again.',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),

                  // Welcome Text
                  Text(
                    'Ready to Play?',
                    style: GoogleFonts.paytoneOne(
                      fontSize: 32,
                      color: const Color(0xFF2C3E50),
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Guess the 5-letter word in 6 tries',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),

                  // Play Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => GameScreen(settings: _settings),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: const Color(0xFF4CAF50).withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'PLAY',
                        style: GoogleFonts.paytoneOne(
                          fontSize: 20,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Settings Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: OutlinedButton(
                      onPressed: () async {
                        final updated = await Navigator.of(context)
                            .push<SettingsModel>(
                          MaterialPageRoute(
                            builder: (_) => SettingsScreen(settings: _settings),
                          ),
                        );
                        if (updated != null) _updateSettings(updated);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF4CAF50),
                        side: const BorderSide(
                          color: Color(0xFF4CAF50),
                          width: 2.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'SETTINGS',
                        style: GoogleFonts.paytoneOne(
                          fontSize: 18,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // How to Play Button
                  TextButton(
                    onPressed: () {
                      _showHowToPlayDialog(context);
                    },
                    child: Text(
                      'How to Play',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showHowToPlayDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'How to Play',
          style: GoogleFonts.paytoneOne(
            color: const Color(0xFF2C3E50),
            fontSize: 24,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHowToPlayRow(
              'Green tile',
              'Letter is correct and in the right spot',
              const Color(0xFF4CAF50),
            ),
            const SizedBox(height: 12),
            _buildHowToPlayRow(
              'Yellow tile',
              'Letter is in the word but wrong spot',
              const Color(0xFFFFB300),
            ),
            const SizedBox(height: 12),
            _buildHowToPlayRow(
              'Gray tile',
              'Letter is not in the word',
              Colors.grey.shade400,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Got it!',
              style: GoogleFonts.paytoneOne(
                color: const Color(0xFF4CAF50),
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHowToPlayRow(String title, String description, Color color) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Text(
              'A',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildDecorativeTiles() {
    final tiles = <Widget>[];
    final colors = [
      const Color(0xFFE91E63), // Pink
      const Color(0xFFFFB300), // Yellow
      const Color(0xFF2196F3), // Blue
      const Color(0xFF4CAF50), // Green
    ];

    final positions = [
      {'top': 100.0, 'left': 20.0, 'rotation': -15.0, 'letter': 'C'},
      {'top': 130.0, 'right': 30.0, 'rotation': 20.0, 'letter': 'E'},
      {'bottom': 200.0, 'left': 30.0, 'rotation': 10.0, 'letter': 'W'},
      {'bottom': 180.0, 'right': 40.0, 'rotation': -10.0, 'letter': 'S'},
      {'top': 400.0, 'left': 40.0, 'rotation': 25.0, 'letter': 'R'},
      {'bottom': 400.0, 'left': 50.0, 'rotation': 15.0, 'letter': 'A'},
      {'bottom': 350.0, 'right': 50.0, 'rotation': -25.0, 'letter': 'O'},
    ];

    for (var i = 0; i < positions.length; i++) {
      final pos = positions[i];
      final color = colors[i % colors.length];

      tiles.add(
        Positioned(
          top: pos['top'] as double?,
          left: pos['left'] as double?,
          bottom: pos['bottom'] as double?,
          right: pos['right'] as double?,
          child: Transform.rotate(
            angle: (pos['rotation'] as double) * 3.14159 / 180,
            child: Container(
              width: 50,
              height: 60,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  pos['letter'] as String,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Add star decorations
    for (var i = 0; i < 6; i++) {
      tiles.add(
        Positioned(
          top: 150.0 + (i * 100),
          left: i.isEven ? 100.0 : null,
          right: i.isOdd ? 100.0 : null,
          child: Icon(
            Icons.star_rounded,
            size: 35,
            color: Colors.grey.shade300,
          ),
        ),
      );
    }

    return tiles;
  }
}

class _ProgressOverview extends StatelessWidget {
  const _ProgressOverview({required this.progress, required this.email});

  final UserProgress progress;
  final String email;

  @override
  Widget build(BuildContext context) {
    final nextXp = progress.level >= LevelingSystem.maxLevel
        ? null
        : progress.xpToNextLevel;

    return Container(
      margin: const EdgeInsets.only(bottom: 32),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            spreadRadius: 5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Email
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: Color(0xFF4CAF50),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  email,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Level Display
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Level',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${progress.level}',
                style: GoogleFonts.paytoneOne(
                  color: const Color(0xFF2C3E50),
                  fontSize: 40,
                  height: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.levelProgress,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 12),

          // XP Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total XP: ${progress.xp}',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (nextXp != null)
                Text(
                  '$nextXp XP to level up',
                  style: const TextStyle(
                    color: Color(0xFF4CAF50),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}