import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

class BoardComponent extends PositionComponent {
  static const int gridSize = 15;
  static const double cellSize = 20;

  @override
  Future<void> onLoad() async {
    size = Vector2(gridSize * cellSize, gridSize * cellSize);
    position = Vector2(30, 50);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final paint = Paint();

    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final x = col * cellSize;
        final y = row * cellSize;
        final rect = Rect.fromLTWH(x, y, cellSize, cellSize);

        // Tentukan warna setiap area
        paint.color = _getCellColor(row, col);
        canvas.drawRect(rect, paint);
      }
    }
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final x = col * cellSize;
        final y = row * cellSize;
        final rect = Rect.fromLTWH(x, y, cellSize, cellSize);

        // Tambahkan border hitam
        paint
          ..style = PaintingStyle.stroke
          ..color = _getColorBorder(row, col)
          ..strokeWidth = 0.5;
        canvas.drawRect(rect, paint);
      }
    }
    _drawZoneBorders(canvas);
    _drawCenterTriangles(canvas);
    _drawHomeCircles(canvas);
    _drawSafeZones(canvas);
    _drawEntryArrows(canvas);
  }

  Color _getColorBorder(int row, int col) {
    // Warna border
    if ((row < 6 && col < 6) ||
        (row < 6 && col > 8) ||
        (row > 8 && col < 6) ||
        (row > 8 && col > 8)) {
      return Colors.transparent;
    }
    return Colors.black;
  }

  Color _getCellColor(int row, int col) {
    if (_isRedHomeBorder(row, col)) return Colors.redAccent;
    if (_isGreenHomeBorder(row, col)) return Colors.green;
    if (_isBlueHomeBorder(row, col)) return Colors.blueAccent;
    if (_isYellowHomeBorder(row, col)) return Colors.yellow[700]!;

    if (_isRedEntryPath(row, col)) return Colors.redAccent;
    if (_isGreenEntryPath(row, col)) return Colors.green;
    if (_isBlueEntryPath(row, col)) return Colors.blueAccent;
    if (_isYellowEntryPath(row, col)) return Colors.yellow[700]!;

    return Colors.white;
  }

  bool _isRedHomeBorder(int row, int col) {
    return row < 6 && col < 6 && (col == 5 || col == 0 || row == 0 || row == 5);
  }

  bool _isGreenHomeBorder(int row, int col) {
    return row < 6 &&
        col > 8 &&
        (col == 9 || col == 14 || row == 0 || row == 5);
  }

  bool _isBlueHomeBorder(int row, int col) {
    return row > 8 &&
        col < 6 &&
        (col == 0 || col == 5 || row == 9 || row == 14);
  }

  bool _isYellowHomeBorder(int row, int col) {
    return row > 8 &&
        col > 8 &&
        (col == 9 || col == 14 || row == 9 || row == 14);
  }

  bool _isRedEntryPath(int row, int col) {
    return (row == 7 && col >= 1 && col < 6) || (row == 6 && col == 1);
  }

  bool _isGreenEntryPath(int row, int col) {
    return (row >= 1 && row < 6 && col == 7) || (row == 1 && col == 8);
  }

  bool _isBlueEntryPath(int row, int col) {
    return (row > 8 && row < 14 && col == 7) || (row == 13 && col == 6);
  }

  bool _isYellowEntryPath(int row, int col) {
    return (row == 7 && col > 8 && col < 14) || (row == 8 && col == 13);
  }

  void _drawCenterTriangles(Canvas canvas) {
    const centerX = cellSize * 6;
    const centerY = cellSize * 6;
    const triangleSize = cellSize * 3;
    const triangle = cellSize * 1.5;

    final fillPaint = Paint();
    final borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // Merah (kiri bawah)
    final redPath = Path()
      ..moveTo(centerX, centerY + triangleSize)
      ..lineTo(centerX + triangle, centerY + triangle)
      ..lineTo(centerX, centerY)
      ..close();
    fillPaint.color = Colors.redAccent;
    canvas.drawPath(redPath, fillPaint);
    canvas.drawPath(redPath, borderPaint);

    // Hijau (kanan atas)
    final greenPath = Path()
      ..moveTo(centerX, centerY)
      ..lineTo(centerX + triangle, centerY + triangle)
      ..lineTo(centerX + triangleSize, centerY)
      ..close();
    fillPaint.color = Colors.green;
    canvas.drawPath(greenPath, fillPaint);
    canvas.drawPath(greenPath, borderPaint);

    // Kuning (kanan bawah)
    final yellowPath = Path()
      ..moveTo(centerX + triangle, centerY + triangle)
      ..lineTo(centerX + triangleSize, centerY + triangleSize)
      ..lineTo(centerX + triangleSize, centerY)
      ..close();
    fillPaint.color = Colors.yellow[700]!;
    canvas.drawPath(yellowPath, fillPaint);
    canvas.drawPath(yellowPath, borderPaint);

    // Biru (kiri bawah)
    final bluePath = Path()
      ..moveTo(centerX + triangle, centerY + triangle)
      ..lineTo(centerX + triangleSize, centerY + triangleSize)
      ..lineTo(centerX, centerY + triangleSize)
      ..close();
    fillPaint.color = Colors.blueAccent;
    canvas.drawPath(bluePath, fillPaint);
    canvas.drawPath(bluePath, borderPaint);
  }

  void _drawZoneBorders(Canvas canvas) {
    final borderPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    void drawRectBorder(double left, double top, double right, double bottom) {
      final lt = Offset(left, top);
      final rt = Offset(right, top);
      final lb = Offset(left, bottom);
      final rb = Offset(right, bottom);

      canvas.drawLine(lt, rt, borderPaint); // top
      canvas.drawLine(lt, lb, borderPaint); // left
      canvas.drawLine(rt, rb, borderPaint); // right
      canvas.drawLine(lb, rb, borderPaint); // bottom
    }

    // Zona merah (kiri atas)
    drawRectBorder(
      cellSize,
      cellSize,
      cellSize * 5,
      cellSize * 5,
    );

    // Zona hijau (kanan atas)
    drawRectBorder(
      cellSize * 10,
      cellSize,
      cellSize * 14,
      cellSize * 5,
    );

    // Zona biru (kiri bawah)
    drawRectBorder(
      cellSize,
      cellSize * 10,
      cellSize * 5,
      cellSize * 14,
    );

    // Zona kuning (kanan bawah)
    drawRectBorder(
      cellSize * 10,
      cellSize * 10,
      cellSize * 14,
      cellSize * 14,
    );
  }

  void _drawHomeCircles(Canvas canvas) {
    const radius = cellSize * 0.5;

    void drawCircle(double cx, double cy, Color fillColor) {
      final paint = Paint()..color = fillColor;
      canvas.drawCircle(Offset(cx, cy), radius, paint);
      canvas.drawCircle(
          Offset(cx, cy),
          radius,
          Paint()
            ..color = Colors.black
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5);
    }

    // Red home circles
    const baseX = 2 * cellSize;
    const baseY = 2 * cellSize;
    drawCircle(baseX, baseY, Colors.redAccent);
    drawCircle(baseX + 2 * cellSize, baseY, Colors.redAccent);
    drawCircle(baseX, baseY + 2 * cellSize, Colors.redAccent);
    drawCircle(baseX + 2 * cellSize, baseY + 2 * cellSize, Colors.redAccent);

    // green home circles
    drawCircle(baseX + 9 * cellSize, baseY, Colors.green);
    drawCircle(baseX + 11 * cellSize, baseY, Colors.green);
    drawCircle(baseX + 9 * cellSize, baseY + 2 * cellSize, Colors.green);
    drawCircle(baseX + 11 * cellSize, baseY + 2 * cellSize, Colors.green);

    // blue home circles
    drawCircle(baseX, baseY + 9 * cellSize, Colors.blueAccent);
    drawCircle(baseX + 2 * cellSize, baseY + 9 * cellSize, Colors.blueAccent);
    drawCircle(baseX, baseY + 11 * cellSize, Colors.blueAccent);
    drawCircle(baseX + 2 * cellSize, baseY + 11 * cellSize, Colors.blueAccent);

    // yellow home circles
    drawCircle(baseX + 9 * cellSize, baseY + 9 * cellSize, Colors.yellow[700]!);
    drawCircle(
        baseX + 11 * cellSize, baseY + 9 * cellSize, Colors.yellow[700]!);
    drawCircle(
        baseX + 9 * cellSize, baseY + 11 * cellSize, Colors.yellow[700]!);
    drawCircle(
        baseX + 11 * cellSize, baseY + 11 * cellSize, Colors.yellow[700]!);
  }

  void _drawSafeZones(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    final safeCells = [
      Vector2(6, 2),
      Vector2(12, 6),
      Vector2(8, 12),
      Vector2(2, 8),
    ];

    for (final cell in safeCells) {
      final cx = cell.x * cellSize + cellSize / 2;
      final cy = cell.y * cellSize + cellSize / 2;
      _drawStar(canvas, cx, cy, cellSize / 2.5, paint);
    }
  }

  void _drawStar(
      Canvas canvas, double cx, double cy, double radius, Paint paint) {
    const int points = 5;
    final path = Path();
    const angle = math.pi / points;

    for (int i = 0; i < 2 * points; i++) {
      final r = (i % 2 == 0) ? radius : radius / 2;
      final x = cx + r * math.cos(i * angle - math.pi / 2);
      final y = cy + r * math.sin(i * angle - math.pi / 2);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawEntryArrows(Canvas canvas) {
    _drawIconArrow(canvas, cellSize * 0, cellSize * 7, Icons.arrow_forward,
        Colors.redAccent);
    _drawIconArrow(canvas, cellSize * 7, cellSize * 0, Icons.arrow_downward,
        Colors.green);
    _drawIconArrow(canvas, cellSize * 7, cellSize * 14, Icons.arrow_upward,
        Colors.blueAccent);
    _drawIconArrow(canvas, cellSize * 14, cellSize * 7, Icons.arrow_back,
        Colors.yellow[700]!);
  }

  void _drawIconArrow(
      Canvas canvas, double x, double y, IconData icon, Color color) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: cellSize,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(x, y));
  }
}
