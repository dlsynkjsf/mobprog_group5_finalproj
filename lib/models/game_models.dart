import 'dart:math';

/// Letter match type like Wordle
enum LetterMatch { correct, present, absent }

/// Game core rules & data (no Flutter imports here)
class GameModel {
  static const int wordLength = 5;
  static const int maxAttempts = 6;

  // fun + normal + nerd + brainrot (all 5 letters)
  static final List<String> _words = [
    // normal / common
    "APPLE",
    "MANGO",
    "WATER",
    "CHAIR",
    "TABLE",
    "SMILE",
    "LIGHT",
    "TEACH",
    "GRIND",
    "VALID",
    "CHILL",
    "GHOST",
    "NODES",
    "ARRAY",
    "STACK",
    "QUEUE",
    "DEBUG",
    "LOGIN",
    "CLASS",
    "PRINT",
    "CLICK",
    "LOGIC",
    // cs-ish / nerd
    "LOOPS",
    "INPUT",
    "SWIFT",
    "GRAPH",
    "BYTES",
    "FLOAT",
    "INTEL",
    "QUERY",
    "CACHE",
    "INDEX",
    // brainrot / fun
    "SIGMA",
    "GYATT",
    "SKIBI",
    "SLAYY",
    "MEOWW",
    "OOMFS",
    "GYAAA",
    "SHEES",
    "RIZZR",
    "NPCSS",
    "BAKAA",
    "SUSSY",
    "CRING",
    "YAPPP",
    "MOBIL",
    "QUIZZ",
    "FINNA",
    "OOMPH",
  ];

  final Random _rng = Random();

  late String targetWord;
  final List<String> guesses = [];
  String currentGuess = '';
  final Map<String, LetterMatch> keyStates = {};

  GameModel() {
    reset();
  }

  void reset() {
    targetWord = _words[_rng.nextInt(_words.length)];
    guesses.clear();
    currentGuess = '';
    keyStates.clear();
  }

  bool get hasWon => guesses.contains(targetWord);
  bool get isGameOver =>
      hasWon || guesses.length >= maxAttempts;

  void addLetter(String letter) {
    if (currentGuess.length >= wordLength) return;
    currentGuess += letter;
  }

  void backspace() {
    if (currentGuess.isEmpty) return;
    currentGuess = currentGuess.substring(0, currentGuess.length - 1);
  }

  /// Evaluate one guess Wordle-style (handles duplicate letters correctly)
  List<LetterMatch> evaluateGuess(String guess) {
    final result =
    List<LetterMatch>.filled(wordLength, LetterMatch.absent);
    final remaining = <String, int>{};

    // First pass: correct positions
    for (int i = 0; i < wordLength; i++) {
      if (guess[i] == targetWord[i]) {
        result[i] = LetterMatch.correct;
      } else {
        remaining[targetWord[i]] =
            (remaining[targetWord[i]] ?? 0) + 1;
      }
    }

    // Second pass: present letters
    for (int i = 0; i < wordLength; i++) {
      if (result[i] == LetterMatch.correct) continue;
      final g = guess[i];
      final cnt = remaining[g] ?? 0;
      if (cnt > 0) {
        result[i] = LetterMatch.present;
        remaining[g] = cnt - 1;
      } else {
        result[i] = LetterMatch.absent;
      }
    }

    return result;
  }

  /// Match for specific tile (row/col)
  LetterMatch? tileMatch(int row, int col) {
    if (row >= guesses.length) return null;
    final guess = guesses[row];
    if (guess.length != wordLength) return null;
    final matches = evaluateGuess(guess);
    return matches[col];
  }

  /// Update keyboard match state after a guess
  void updateKeyboardState(String guess) {
    final matches = evaluateGuess(guess);
    for (int i = 0; i < wordLength; i++) {
      final ch = guess[i];
      final m = matches[i];
      final prev = keyStates[ch];

      if (prev == null) {
        keyStates[ch] = m;
      } else {
        // precedence: correct > present > absent
        if (m == LetterMatch.correct ||
            (m == LetterMatch.present &&
                prev == LetterMatch.absent)) {
          keyStates[ch] = m;
        }
      }
    }
  }

  LetterMatch? keyMatch(String key) {
    return keyStates[key];
  }
}

/// Result of pressing ENTER (submitting a guess)
class SubmitResult {
  final bool invalidLength;
  final bool gameFinished;
  final bool won;

  SubmitResult({
    required this.invalidLength,
    required this.gameFinished,
    required this.won,
  });

  factory SubmitResult.invalidLength() => SubmitResult(
    invalidLength: true,
    gameFinished: false,
    won: false,
  );

  factory SubmitResult.normal({required bool gameFinished, required bool won}) =>
      SubmitResult(
        invalidLength: false,
        gameFinished: gameFinished,
        won: won,
      );
}

/// Model for app settings
class SettingsModel {
  bool vibration;
  bool sound;

  SettingsModel({
    this.vibration = true,
    this.sound = true,
  });

  SettingsModel copyWith({bool? vibration, bool? sound}) {
    return SettingsModel(
      vibration: vibration ?? this.vibration,
      sound: sound ?? this.sound,
    );
  }
}
