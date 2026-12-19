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

class TruckSpec {
  final Animal animal;
  final int capacity; // 3 sampai 7 hewan

  const TruckSpec(this.animal, this.capacity);

  String get sizeLabel {
    if (capacity <= 3) return 'Truk Mini';
    if (capacity == 4) return 'Truk Sedang';
    if (capacity == 5) return 'Truk Besar';
    if (capacity == 6) return 'Truk Jumbo';
    return 'Truk Trailer';
  }
}

class LevelDef {
  final List<TruckSpec> trucks;
  final List<List<Animal>> pens;
  final int waitingSlots;

  const LevelDef({
    required this.trucks,
    required this.pens,
    this.waitingSlots = 5,
  });
}
