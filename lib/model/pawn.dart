import 'package:ludo_game/data/paths/pawn_path.dart';
import 'package:ludo_game/model/player.dart';

class Pawn {
  final int id;
  final Player owner;
  bool isAtHome = true;
  int position = -1; 
  late PawnPath path;

  Pawn({
    required this.id,
    required this.owner,
  });

  void reset() {
    isAtHome = true;
    position = -1;
  }

  void move(int steps) {
    if (isAtHome && steps == 6) {
      position = 0;
      isAtHome = false;
    } else if (!isAtHome) {
      position += steps;
    }
  }

  bool canMove(int steps) {
    if (isAtHome) {
      return steps == 6;
    } else {
      return position + steps < path.length;
    }
  }
}
