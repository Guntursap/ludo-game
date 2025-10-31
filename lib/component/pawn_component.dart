import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:ludo_game/model/pawn.dart';

class PawnComponent extends PositionComponent with TapCallbacks{
  final Pawn pawn;
  final int id;
  int pathIndex = -1;
  final Color color;
  final Vector2 initialPosition;
  final List<Vector2> path;
  static const double pawnSize = 20.0;
  void Function()? onSelected;

  PawnComponent({
    required this.pawn,
    required this.id,
    required this.color,
    required this.initialPosition,
    required this.path,
    this.onSelected,
  }) : super(
          position: initialPosition,
          size: Vector2.all(pawnSize),
        );

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final paint = Paint()..color = color;
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2, paint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: '${id + 1}',
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        (size.x - textPainter.width) / 2,
        (size.y - textPainter.height) / 2,
      ),
    );
  }

  void moveTo(Vector2 newPosition) {
    position = newPosition;
  }

  @override
  bool onTapDown(TapDownEvent event) {
    onSelected?.call();
    return true;
  }
}
