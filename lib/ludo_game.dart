import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:ludo_game/component/board_component.dart';
import 'package:ludo_game/component/dice_component.dart';
import 'package:ludo_game/component/pawn_component.dart';
import 'package:ludo_game/data/paths/blue_path.dart';
import 'package:ludo_game/data/paths/green_path.dart';
import 'package:ludo_game/data/paths/pawn_path.dart';
import 'package:ludo_game/data/paths/red_path.dart';
import 'package:ludo_game/data/paths/yellow_path.dart';
import 'package:ludo_game/model/dice.dart';
import 'package:ludo_game/model/player.dart';
import 'package:ludo_game/model/turn_manager.dart';
import 'package:ludo_game/utils/position_helper.dart';
import 'package:ludo_game/utils/safe_position.dart';

class LudoGame extends FlameGame {
  int _lastDiceValue = 0;
  late final TurnManager turnManager;
  final List<PawnComponent> redPawns = [];
  final cellSize = BoardComponent.cellSize;

  late final DiceComponent dice;
  bool hasMoved = false;
  bool hasRolled = false;
  final Map<Player, List<Vector2>> playerHomePositions = {};

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    final board = BoardComponent();
    add(board);

    // Initialize the turn manager with players
    turnManager = TurnManager([
      Player(name: 'Red', color: Colors.redAccent),
      Player(name: 'Green', color: Colors.green),
      Player(name: 'Yellow', color: Colors.yellow[700]!),
      Player(name: 'Blue', color: Colors.blueAccent),
    ]);

    dice = DiceComponent(
      onRoll: (value) {
        if (hasRolled && !hasMoved) {
          // Sudah roll, belum gerak → jangan roll lagi
          print('Sudah roll, belum bergerak. Tidak bisa roll lagi.');
          return;
        }
        _lastDiceValue = Dice().roll(); // roll manual
        dice.value = _lastDiceValue;
        hasMoved = false;
        hasRolled = true;

        // Cek apakah ada pawn yang bisa bergerak
        final currentPlayer = turnManager.currentPlayer;
        final hasMovablePawn = currentPlayer.pawns.any(
          (pawn) => pawn.canMove(_lastDiceValue),
        );

        // Jika tidak ada pawn yang bisa digerakkan, lanjutkan giliran
        if (!hasMovablePawn) {
          hasRolled = false;
          turnManager.nextTurn();
          dice.setColor(turnManager.currentPlayer.color);
        }

        final movablePawns = currentPlayer.pawns
            .where((p) => p.canMove(_lastDiceValue))
            .toList();
        if (movablePawns.length == 1) {
          final pawn = movablePawns.first;
          final pawnComponent = children.whereType<PawnComponent>().firstWhere(
                (pc) => pc.pawn == pawn,
              );

          pawn.move(_lastDiceValue);
          pawnComponent.pathIndex = pawn.position;
          pawnComponent.moveTo(pawnComponent.path[pawnComponent.pathIndex]);

          hasMoved = true;
          hasRolled = false;

          if (_lastDiceValue != 6) {
            turnManager.nextTurn();
            dice.setColor(turnManager.currentPlayer.color);
          }
        }

        print('Giliran: ${currentPlayer.name}, Dadu: $_lastDiceValue');
      },
    );

    add(dice);

    final boardPosition = Vector2(30, 50);
    final redHomes = [
      gridToPosition(1, 1, cellSize, boardPosition),
      gridToPosition(1, 3, cellSize, boardPosition),
      gridToPosition(3, 1, cellSize, boardPosition),
      gridToPosition(3, 3, cellSize, boardPosition),
    ];

    final blueHomes = [
      gridToPosition(10, 1, cellSize, boardPosition),
      gridToPosition(10, 3, cellSize, boardPosition),
      gridToPosition(12, 1, cellSize, boardPosition),
      gridToPosition(12, 3, cellSize, boardPosition),
    ];

    final greenHomes = [
      gridToPosition(1, 10, cellSize, boardPosition),
      gridToPosition(1, 12, cellSize, boardPosition),
      gridToPosition(3, 10, cellSize, boardPosition),
      gridToPosition(3, 12, cellSize, boardPosition),
    ];

    final yellowHomes = [
      gridToPosition(10, 10, cellSize, boardPosition),
      gridToPosition(10, 12, cellSize, boardPosition),
      gridToPosition(12, 10, cellSize, boardPosition),
      gridToPosition(12, 12, cellSize, boardPosition),
    ];

    final redPath = generateRedPath(cellSize, boardPosition);
    final bluePath = generateBluePath(cellSize, boardPosition);
    final greenPath = generateGreenPath(cellSize, boardPosition);
    final yellowPath = generateYellowPath(cellSize, boardPosition);

    spawnPawns(turnManager.players[0], redHomes, redPath);
    spawnPawns(turnManager.players[1], greenHomes, greenPath);
    spawnPawns(turnManager.players[2], yellowHomes, yellowPath);
    spawnPawns(turnManager.players[3], blueHomes, bluePath);
  }

  void spawnPawns(
      Player player, List<Vector2> homePositions, List<Vector2> path) {
    playerHomePositions[player] = homePositions;
    for (var i = 0; i < player.pawns.length; i++) {
      final model = player.pawns[i];
      model.path = PawnPath(path);

      late final PawnComponent pawnComponent;
      pawnComponent = PawnComponent(
        id: i,
        pawn: model,
        color: player.color,
        initialPosition: homePositions[i],
        path: path,
        onSelected: () {
          if (!hasRolled || hasMoved) return; // sudah bergerak di giliran ini
          if (turnManager.currentPlayer != model.owner) return;

          if (!model.canMove(_lastDiceValue)) return;

          model.move(_lastDiceValue);
          pawnComponent.pathIndex = model.position;

          if (pawnComponent.pathIndex >= path.length) {
            pawnComponent.pathIndex = path.length - 1;
          }

          pawnComponent.moveTo(path[pawnComponent.pathIndex]);
          final currentPos = model.path.positions[model.position];
          print(
              'Pawn ${model.id} (${model.owner.color}) moved to position ${model.position} at $currentPos');
          List<Vector2> safeZonePixelPositions = safeZonePositions
              .map((cell) => Vector2(cell.x * cellSize + cellSize / 2,
                  cell.y * cellSize + cellSize / 2))
              .toList();

          bool captured = false;
          for (final otherPlayer in turnManager.players) {
            if (otherPlayer == model.owner) continue;

            for (final otherPawn in otherPlayer.pawns) {
              if (otherPawn.isAtHome) continue;

              final otherPos = otherPawn.path.positions[otherPawn.position];

              if ((otherPos - currentPos).length < 0.01) {
                final isInSafeZone = safeZonePixelPositions.any(
                  (safe) => (safe - currentPos).length < 0.01,
                );

                print('safeZonePositions: $safeZonePixelPositions');
                print('Current Position: $currentPos');
                print('Other Position: $otherPos');
                print('Is in safe zone: $isInSafeZone');

                if (!isInSafeZone) {
                  print(
                      'Pawn ${otherPawn.id} (${otherPawn.owner.color}) captured by ${model.owner.name}');
                  otherPawn.reset();

                  final capturedComponent =
                      children.whereType<PawnComponent>().firstWhere(
                            (pc) => pc.pawn == otherPawn,
                          );

                  // 🔽 KEMBALIKAN ke posisi home-nya
                  final index = otherPawn.id;
                  final homePos = playerHomePositions[otherPawn.owner]![index];
                  capturedComponent
                    ..pathIndex = -1
                    ..moveTo(homePos);

                  captured = true;
                  break;
                }
              }
            }

            if (captured) break;
          }

          hasMoved = true;
          hasRolled = false;
          // Jika sudah bergerak, ganti giliran
          if (_lastDiceValue != 6 && !captured) {
            turnManager.nextTurn();
            dice.setColor(turnManager.currentPlayer.color);
          }
        },
      );

      add(pawnComponent);
    }
  }
}
