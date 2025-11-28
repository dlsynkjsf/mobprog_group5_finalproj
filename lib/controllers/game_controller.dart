import '../models/game_models.dart';

/// Controller = handles input from the view, updates the GameModel,
/// and returns results the view can react to.
class GameController {
  final GameModel model = GameModel();

  void newGame() {
    model.reset();
  }

  /// Handle a key tap from the on-screen keyboard.
  /// Returns a SubmitResult ONLY when ENTER is pressed.
  SubmitResult? onKeyTap(String key) {
    if (key == 'ENTER') {
      return _submitGuess();
    } else if (key == 'DEL') {
      model.backspace();
      return null;
    } else {
      model.addLetter(key);
      return null;
    }
  }

  SubmitResult _submitGuess() {
    if (model.currentGuess.length != GameModel.wordLength) {
      return SubmitResult.invalidLength();
    }

    final guess = model.currentGuess;
    model.guesses.add(guess);
    model.updateKeyboardState(guess);
    final won = model.hasWon;
    final finished = model.isGameOver;
    model.currentGuess = '';

    return SubmitResult.normal(
      gameFinished: finished,
      won: won,
    );
  }
}
