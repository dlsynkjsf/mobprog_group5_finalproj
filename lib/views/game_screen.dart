import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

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
        SnackBar(
          content: const Text('Word must be 5 letters.'),
          duration: const Duration(milliseconds: 900),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
          content: Text('🎉 Gained ${LevelingSystem.xpPerDiscovery} XP!'),
          duration: const Duration(milliseconds: 1500),
          backgroundColor: const Color(0xFF4CAF50),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update XP: $e'),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _showEndDialog(bool won) {
    final model = _controller.model;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          won ? "You Won! 🎉" : "Game Over",
          style: GoogleFonts.paytoneOne(
            color: const Color(0xFF2C3E50),
            fontSize: 24,
          ),
        ),
        content: Text(
          "The word was: ${model.targetWord.toUpperCase()}",
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _dialogShown = false;
              setState(() {
                _controller.newGame();
              });
            },
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF4CAF50),
            ),
            child: Text(
              "Play Again",
              style: GoogleFonts.paytoneOne(fontSize: 14),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey.shade600,
            ),
            child: const Text("Back to Home"),
          ),
        ],
      ),
    );
  }

  Color _tileColorForMatch(LetterMatch? match) {
    if (match == null) return Colors.white;

    switch (match) {
      case LetterMatch.correct:
        return const Color(0xFF4CAF50);
      case LetterMatch.present:
        return const Color(0xFFFFB300);
      case LetterMatch.absent:
        return Colors.grey.shade400;
    }
  }

  Color _keyColorForMatch(LetterMatch? match) {
    if (match == null) {
      return Colors.grey.shade300;
    }
    switch (match) {
      case LetterMatch.correct:
        return const Color(0xFF4CAF50);
      case LetterMatch.present:
        return const Color(0xFFFFB300);
      case LetterMatch.absent:
        return Colors.grey.shade500;
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = _controller.model;
    final currentRowIndex = model.guesses.length;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.grey.shade100,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Color(0xFF2C3E50)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "TermGuessr",
          style: GoogleFonts.paytoneOne(
            fontSize: 24,
            color: const Color(0xFF2C3E50),
            letterSpacing: 1,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF2C3E50)),
            onPressed: () {
              setState(() {
                _dialogShown = false;
                _controller.newGame();
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 24),

          // Game Board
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

          // Keyboard
          _buildKeyboard(model),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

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
        margin: const EdgeInsets.all(3),
        width: 62,
        height: 62,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: char.isEmpty ? Colors.grey.shade400 : Colors.transparent,
            width: 2,
          ),
          boxShadow: match != null
              ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ]
              : [],
        ),
        child: Text(
          char.toUpperCase(),
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: match == null ? const Color(0xFF2C3E50) : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildKeyboard(GameModel model) {
    const row1 = "QWERTYUIOP";
    const row2 = "ASDFGHJKL";
    const row3 = "ZXCVBNM";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _keyRow(row1.split(''), model),
          _keyRow(row2.split(''), model),
          _keyRow(['ENTER', ...row3.split(''), 'DEL'], model),
        ],
      ),
    );
  }

  Widget _keyRow(List<String> keys, GameModel model) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: keys.map((k) {
          final bool special = k == "ENTER" || k == "DEL";
          final LetterMatch? match = special ? null : model.keyMatch(k);

          final Color bgColor = special
              ? Colors.grey.shade400
              : _keyColorForMatch(match);

          return Expanded(
            flex: special ? 2 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.5),
              child: SizedBox(
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: bgColor,
                    foregroundColor: match == null ? const Color(0xFF2C3E50) : Colors.white,
                    elevation: 3,
                    shadowColor: Colors.black.withValues(alpha: 0.2),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  onPressed: () => _handleKeyTap(k),
                  child: Center(
                    child: Text(
                      k == "DEL" ? "⌫" : k,
                      style: TextStyle(
                        fontSize: special ? 12 : 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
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