import 'dart:ui';

import 'package:ludo_game/model/pawn.dart';

class Player {
  final String name;
  final Color color;
  late List<Pawn> pawns;

  Player({required this.name, required this.color}) {
    pawns = List.generate(4, (index) => Pawn(id: index, owner: this));
  }
}
