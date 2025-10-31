import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:ludo_game/model/dice.dart';

class DiceComponent extends PositionComponent with TapCallbacks {
  final Dice _dice = Dice();
  int value = 1;
  final void Function(int)? onRoll;
  Color diceColor = Colors.redAccent; // default putih


  DiceComponent({this.onRoll}) {
    size = Vector2.all(60); // ukuran default jika belum diatur
    position = Vector2(150, 500); // posisi default jika belum diatur
  }

  void roll() {
    value = _dice.roll(); // gunakan model
    onRoll?.call(value);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final paint = Paint()..color = diceColor;
    canvas.drawRect(size.toRect(), paint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: '$value',
        style: const TextStyle(fontSize: 24, color: Colors.black),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
          (size.x - textPainter.width) / 2, (size.y - textPainter.height) / 2),
    );
  }

  @override
  bool onTapDown(TapDownEvent event) {
    onRoll?.call(value);
    return true;
  }

  void setColor(Color color) {
    diceColor = color;
  }
}
