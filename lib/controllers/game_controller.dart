import '../models/game_models.dart';

class GameController {
  final GameModel model = GameModel();

  void newGame() {
    model.reset();
  }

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
