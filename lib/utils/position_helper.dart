import 'package:flame/components.dart';


Vector2 gridToPosition(num row, num col, double cellSize, Vector2 boardPosition) {
  return Vector2(
    col * cellSize + boardPosition.x + cellSize / 2,
    row * cellSize + boardPosition.y + cellSize / 2,
  );
}

