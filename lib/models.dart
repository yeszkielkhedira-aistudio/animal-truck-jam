import 'package:flutter/material.dart';

enum Direction { up, down, left, right }

enum Animal {
  cow('🐄', Color(0xFF66BB6A)),
  pig('🐷', Color(0xFFF48FB1)),
  sheep('🐑', Color(0xFF90A4AE)),
  chicken('🐔', Color(0xFFFFCA28)),
  horse('🐴', Color(0xFFA1887F)),
  duck('🦆', Color(0xFFFFB74D)),
  cat('🐱', Color(0xFFBA68C8)),
  dog('🐶', Color(0xFF64B5F6));

  const Animal(this.emoji, this.color);
  final String emoji;
  final Color color;
}

class GridPoint {
  final int r, c;
  const GridPoint(this.r, this.c);
}

class Truck {
  final int id;
  int row;
  int col;
  final int length;
  final Direction dir;
  final Animal animal;
  bool exited = false;

  Truck({
    required this.id,
    required this.row,
    required this.col,
    required this.length,
    required this.dir,
    required this.animal,
  });

  bool get isHorizontal => dir == Direction.left || dir == Direction.right;

  List<GridPoint> get cells => List.generate(length, (i) {
        return isHorizontal
            ? GridPoint(row, col + i)
            : GridPoint(row + i, col);
      });
}

class TruckDef {
  final int row, col, length;
  final Direction dir;
  final Animal animal;
  const TruckDef(this.row, this.col, this.length, this.dir, this.animal);
}

class LevelDef {
  final int rows, cols;
  final List<TruckDef> trucks;
  const LevelDef({required this.rows, required this.cols, required this.trucks});
}
