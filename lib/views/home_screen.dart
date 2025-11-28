import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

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
      appBar: AppBar(
        title: const Text('TermGuessr'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (user != null)
                StreamBuilder<UserProgress>(
                  stream: _progressService.progressStream(user.uid),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.only(bottom: 24),
                        child: CircularProgressIndicator(),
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
                const Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: Text('No user found. Please sign in again.'),
                ),
              const Text(
                'Welcome to TermGuessr!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GameScreen(settings: _settings),
                      ),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Play', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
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
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Settings', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(email, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(
              'Level ${progress.level}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (nextXp != null) Text('Next level in $nextXp XP'),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: progress.levelProgress),
            const SizedBox(height: 8),
            Text('Total XP: ${progress.xp}'),
          ],
        ),
      ),
    );
  }
}
