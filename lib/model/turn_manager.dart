import 'package:ludo_game/model/player.dart';

class TurnManager {
  final List<Player> players;
  int currentIndex = 0;

  void Function(Player currentPlayer)? onTurnChanged;

  TurnManager(this.players);

  Player get currentPlayer => players[currentIndex];

  void nextTurn({bool repeatTurn = false}) {
    if (!repeatTurn) {
      currentIndex = (currentIndex + 1) % players.length;
    }

    onTurnChanged?.call(currentPlayer);
  }

}
