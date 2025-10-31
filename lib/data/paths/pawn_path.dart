import 'package:flame/components.dart';

class PawnPath {
  final List<Vector2> positions;

  PawnPath(this.positions);

  Vector2 getPositionAt(int step) {
    if (step < 0 || step >= positions.length) {
      throw Exception("Invalid step: $step");
    }
    return positions[step];
  }

  int get length => positions.length;
}
