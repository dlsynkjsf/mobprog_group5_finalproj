import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/game_controller.dart';
import '../models/game_models.dart';
import '../models/user_progress.dart';
import '../services/user_progress_service.dart';

class GameScreen extends StatefulWidget {
  final SettingsModel settings;

  const GameScreen({super.key, required this.settings});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final GameController _controller = GameController();
  final UserProgressService _progressService = UserProgressService();

  bool _dialogShown = false;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _shakeAnimation = CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticIn,
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _haptic() async {
    if (!widget.settings.vibration) return;
    HapticFeedback.mediumImpact();
  }

  Future<void> _handleKeyTap(String key) async {
    await _haptic();
    if (!mounted) return;

    final result = _controller.onKeyTap(key);

    if (result == null) {
      setState(() {});
      return;
    }

    if (result.invalidLength) {
      _shakeController.forward(from: 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Word must be 5 letters.'),
          duration: Duration(milliseconds: 900),
        ),
      );
      return;
    }

    setState(() {});

    if (result.gameFinished && !_dialogShown) {
      _dialogShown = true;
      if (result.won) {
        await _awardDiscoveryXp();
      }
      if (!mounted) return;
      _showEndDialog(result.won);
    }
  }

  Future<void> _awardDiscoveryXp() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await _progressService.recordSuccessfulDiscovery(uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gained ${LevelingSystem.xpPerDiscovery} XP!'),
          duration: const Duration(milliseconds: 900),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update XP: $e')));
    }
  }

  void _showEndDialog(bool won) {
    final model = _controller.model;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(won ? "You Won! 🎉" : "You Lost 😭"),
        content: Text("The word was: ${model.targetWord}"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _dialogShown = false;
              setState(() {
                _controller.newGame();
              });
            },
            child: const Text("Play Again"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("Back to Home"),
          ),
        ],
      ),
    );
  }

  // ------- TILE AND KEYBOARD COLORS -------

  Color _tileColorForMatch(LetterMatch? match) {
    if (match == null) return Colors.grey.shade900;

    switch (match) {
      case LetterMatch.correct:
        return Colors.green;
      case LetterMatch.present:
        return Colors.orange;
      case LetterMatch.absent:
        return Colors.grey;
    }
  }

  /// UPDATED as requested:
  /// - match = null  → light gray
  /// - absent        → dark gray
  Color _keyColorForMatch(LetterMatch? match) {
    if (match == null) {
      return Colors.grey.shade600; // light gray
    }
    switch (match) {
      case LetterMatch.correct:
        return Colors.green;
      case LetterMatch.present:
        return Colors.orange;
      case LetterMatch.absent:
        return Colors.grey.shade800; // dark gray
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = _controller.model;
    final currentRowIndex = model.guesses.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Game"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _dialogShown = false;
                _controller.newGame();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          const Text(
            "Guess the 5-letter word",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          // ---------- BOARD ----------
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(GameModel.maxAttempts, (row) {
                final guess = row < model.guesses.length
                    ? model.guesses[row]
                    : row == model.guesses.length
                    ? model.currentGuess
                    : "";

                final rowTiles = Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(GameModel.wordLength, (col) {
                    return _buildTile(
                      row: row,
                      col: col,
                      guess: guess,
                      model: model,
                    );
                  }),
                );

                if (row == currentRowIndex && !_dialogShown) {
                  return AnimatedBuilder(
                    animation: _shakeAnimation,
                    builder: (context, child) {
                      final offsetX = sin(_shakeAnimation.value * pi * 4) * 8;
                      return Transform.translate(
                        offset: Offset(offsetX, 0),
                        child: child,
                      );
                    },
                    child: rowTiles,
                  );
                } else {
                  return rowTiles;
                }
              }),
            ),
          ),

          _buildKeyboard(model),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ---------- TILE WITH FLIP ANIMATION ----------

  Widget _buildTile({
    required int row,
    required int col,
    required String guess,
    required GameModel model,
  }) {
    final bool hasGuessChar = col < guess.length;
    final String char = hasGuessChar ? guess[col] : '';
    final LetterMatch? match = row < model.guesses.length
        ? model.tileMatch(row, col)
        : null;

    final Color bgColor = _tileColorForMatch(match);
    final tileKey = ValueKey('$row-$col-$char-$match');

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        final rotateAnim = Tween<double>(
          begin: pi / 2,
          end: 0,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

        return AnimatedBuilder(
          animation: rotateAnim,
          child: child,
          builder: (context, child) {
            final angle = rotateAnim.value;
            return Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(angle),
              alignment: Alignment.center,
              child: child,
            );
          },
        );
      },
      child: Container(
        key: tileKey,
        margin: const EdgeInsets.all(4),
        width: 50,
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey.shade700, width: 1),
        ),
        child: Text(
          char,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ---------- KEYBOARD ----------

  Widget _buildKeyboard(GameModel model) {
    const row1 = "QWERTYUIOP";
    const row2 = "ASDFGHJKL";
    const row3 = "ZXCVBNM";

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _keyRow(row1.split(''), model),
        _keyRow(row2.split(''), model),
        _keyRow(['ENTER', ...row3.split(''), 'DEL'], model),
      ],
    );
  }

  Widget _keyRow(List<String> keys, GameModel model) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
      child: Row(
        children: keys.map((k) {
          final bool special = k == "ENTER" || k == "DEL";
          final LetterMatch? match = special ? null : model.keyMatch(k);

          final Color bgColor = special
              ? Colors.grey.shade700
              : _keyColorForMatch(match);

          return Expanded(
            flex: special ? 2 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: SizedBox(
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: bgColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => _handleKeyTap(k),
                  child: Center(
                    child: Text(
                      k == "DEL" ? "⌫" : k,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
