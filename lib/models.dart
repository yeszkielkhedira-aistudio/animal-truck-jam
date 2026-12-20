import 'package:flutter/material.dart';

enum Animal {
  cow('🐄', 'Sapi', Color(0xFF43A047), Color(0xFF1B5E20)),
  pig('🐷', 'Babi', Color(0xFFEC407A), Color(0xFF880E4F)),
  sheep('🐑', 'Domba', Color(0xFF78909C), Color(0xFF37474F)),
  chicken('🐔', 'Ayam', Color(0xFFFFB300), Color(0xFFE65100)),
  horse('🐴', 'Kuda', Color(0xFF8D6E63), Color(0xFF3E2723)),
  duck('🦆', 'Bebek', Color(0xFFFF7043), Color(0xFFBF360C)),
  cat('🐱', 'Kucing', Color(0xFFAB47BC), Color(0xFF4A148C)),
  dog('🐶', 'Anjing', Color(0xFF29B6F6), Color(0xFF01579B));

  const Animal(this.emoji, this.label, this.primary, this.dark);
  final String emoji;
  final String label;
  final Color primary;
  final Color dark;
}

enum Direction {
  up(0, -1),
  down(0, 1),
  left(-1, 0),
  right(1, 0);

  const Direction(this.dr, this.dc);
  final int dr;
  final int dc;
}

class TruckSpec {
  final Animal animal;
  final int capacity; // 3 sampai 7

  const TruckSpec(this.animal, this.capacity);

  String get sizeLabel {
    if (capacity <= 3) return 'Mini';
    if (capacity == 4) return 'Sedang';
    if (capacity == 5) return 'Besar';
    if (capacity == 6) return 'Jumbo';
    return 'Trailer';
  }
}

class GridVehicleDef {
  final int row;
  final int col;
  final int length;
  final Direction dir;
  final Animal animal;
  final bool isTruck;
  final int capacity;

  const GridVehicleDef({
    required this.row,
    required this.col,
    required this.length,
    required this.dir,
    required this.animal,
    this.isTruck = false,
    this.capacity = 0,
  });
}

class GridVehicle {
  final int id;
  final int row;
  final int col;
  final int length;
  final Direction dir;
  final Animal animal;
  final bool isTruck;
  final int capacity;
  bool exited = false;

  GridVehicle({
    required this.id,
    required this.row,
    required this.col,
    required this.length,
    required this.dir,
    required this.animal,
    required this.isTruck,
    required this.capacity,
  });

  List<int> get rows => List.generate(
      length, (i) => dir == Direction.up || dir == Direction.down ? row + i : row);
  List<int> get cols => List.generate(
      length, (i) => dir == Direction.left || dir == Direction.right ? col + i : col);
}

class LevelDef {
  final int rows;
  final int cols;
  final List<TruckSpec> initialBays;
  final List<GridVehicleDef> vehicles;
  final List<Animal> queue;
  final int waitingSlots;

  const LevelDef({
    required this.rows,
    required this.cols,
    required this.initialBays,
    required this.vehicles,
    required this.queue,
    this.waitingSlots = 5,
  });
}
