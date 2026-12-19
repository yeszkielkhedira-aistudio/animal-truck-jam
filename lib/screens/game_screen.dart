import 'dart:math' show min;
import 'package:flutter/material.dart';
import '../levels.dart';
import '../models.dart';
import '../storage.dart';

class GameScreen extends StatefulWidget {
  final int levelIndex;
  const GameScreen({super.key, required this.levelIndex});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late LevelDef level;
  late List<Truck> trucks;
  int moves = 0;

  @override
  void initState() {
    super.initState();
    level = levels[widget.levelIndex];
    trucks = List.generate(
      level.trucks.length,
      (i) => Truck(
        id: i,
        row: level.trucks[i].row,
        col: level.trucks[i].col,
        length: level.trucks[i].length,
        dir: level.trucks[i].dir,
        animal: level.trucks[i].animal,
      ),
    );
  }

  void _reset() {
    setState(() {
      trucks = List.generate(
        level.trucks.length,
        (i) => Truck(
          id: i,
          row: level.trucks[i].row,
          col: level.trucks[i].col,
          length: level.trucks[i].length,
          dir: level.trucks[i].dir,
          animal: level.trucks[i].animal,
        ),
      );
      moves = 0;
    });
  }

  bool _inGrid(int r, int c) =>
      r >= 0 && r < level.rows && c >= 0 && c < level.cols;

  bool _occupiedByOther(int r, int c, Truck self) {
    for (final t in trucks) {
      if (t.exited || t.id == self.id) continue;
      for (final p in t.cells) {
        if (p.r == r && p.c == c) return true;
      }
    }
    return false;
  }

  bool _canMoveStep(Truck t, int steps) {
    for (final p in t.cells) {
      int nr, nc;
      switch (t.dir) {
        case Direction.right:
          nr = p.r;
          nc = p.c + steps;
        case Direction.left:
          nr = p.r;
          nc = p.c - steps;
        case Direction.down:
          nr = p.r + steps;
          nc = p.c;
        case Direction.up:
          nr = p.r - steps;
          nc = p.c;
      }
      if (!_inGrid(nr, nc)) return false;
      if (_occupiedByOther(nr, nc, t)) return false;
    }
    return true;
  }

  bool _isAtEdge(int row, int col, int len, Direction dir) {
    switch (dir) {
      case Direction.right:
        return col + len - 1 == level.cols - 1;
      case Direction.left:
        return col == 0;
      case Direction.down:
        return row + len - 1 == level.rows - 1;
      case Direction.up:
        return row == 0;
    }
  }

  void _tapTruck(Truck t) {
    if (t.exited) return;

    int step = 0;
    while (_canMoveStep(t, step + 1)) {
      step++;
    }

    int nr = t.row, nc = t.col;
    switch (t.dir) {
      case Direction.right:
        nc += step;
      case Direction.left:
        nc -= step;
      case Direction.down:
        nr += step;
      case Direction.up:
        nr -= step;
    }

    bool canExit = _isAtEdge(nr, nc, t.length, t.dir);

    setState(() {
      if (canExit) {
        t.exited = true;
        moves++;
      } else if (step > 0) {
        t.row = nr;
        t.col = nc;
        moves++;
      }
    });

    _checkState();
  }

  void _checkState() {
    if (trucks.every((t) => t.exited)) {
      _onWin();
      return;
    }
    bool anyProgress = false;
    for (final t in trucks) {
      if (t.exited) continue;
      if (_canMoveStep(t, 1)) {
        anyProgress = true;
        break;
      }
      if (_isAtEdge(t.row, t.col, t.length, t.dir)) {
        anyProgress = true;
        break;
      }
    }
    if (!anyProgress) _onStuck();
  }

  Future<void> _onWin() async {
    await Storage.markCompleted(widget.levelIndex + 1);
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('🎉 Level Complete!'),
        content: Text('Selesai dalam $moves langkah.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Level List'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              if (widget.levelIndex + 1 < levels.length) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) =>
                        GameScreen(levelIndex: widget.levelIndex + 1),
                  ),
                );
              } else {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }

  void _onStuck() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('😵 Stuck!'),
        content: const Text('Tidak ada truk yang bisa bergerak. Coba restart.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Level List'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _reset();
            },
            child: const Text('Restart'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      body: SafeArea(
        child: Column(
          children: [
            _hud(),
            Expanded(child: _grid()),
          ],
        ),
      ),
    );
  }

  Widget _hud() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
          ),
          Text(
            'Level ${widget.levelIndex + 1}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Text('Langkah: $moves', style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _reset,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }

  Widget _grid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellSize = min(
              constraints.maxWidth / level.cols,
              constraints.maxHeight / level.rows,
            ) -
            2;
        final w = cellSize * level.cols;
        final h = cellSize * level.rows;

        return Center(
          child: SizedBox(
            width: w,
            height: h,
            child: GestureDetector(
              onTapDown: (d) {
                final c = (d.localPosition.dx / cellSize).floor();
                final r = (d.localPosition.dy / cellSize).floor();
                for (final t in trucks) {
                  if (t.exited) continue;
                  if (t.cells.any((p) => p.r == r && p.c == c)) {
                    _tapTruck(t);
                    break;
                  }
                }
              },
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.green.shade300,
                        width: 3,
                      ),
                    ),
                  ),
                  ...List.generate(level.rows * level.cols, (i) {
                    final r = i ~/ level.cols;
                    final c = i % level.cols;
                    return Positioned(
                      left: c * cellSize,
                      top: r * cellSize,
                      width: cellSize,
                      height: cellSize,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.grey.shade100,
                            width: 0.5,
                          ),
                        ),
                      ),
                    );
                  }),
                  ...trucks.where((t) => !t.exited).map((t) {
                    return Positioned(
                      left: t.col * cellSize + 3,
                      top: t.row * cellSize + 3,
                      width: (t.isHorizontal ? t.length : 1) * cellSize - 6,
                      height: (t.isHorizontal ? 1 : t.length) * cellSize - 6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: t.animal.color,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              t.animal.emoji,
                              style: const TextStyle(fontSize: 26),
                            ),
                            Positioned(
                              right: t.dir == Direction.right ? 4 : null,
                              left: t.dir == Direction.left ? 4 : null,
                              top: t.dir == Direction.up ? 4 : null,
                              bottom: t.dir == Direction.down ? 4 : null,
                              child: Icon(
                                _arrowIcon(t.dir),
                                size: 14,
                                color: Colors.white.withOpacity(0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _arrowIcon(Direction d) {
    switch (d) {
      case Direction.right:
        return Icons.arrow_forward;
      case Direction.left:
        return Icons.arrow_back;
      case Direction.up:
        return Icons.arrow_upward;
      case Direction.down:
        return Icons.arrow_downward;
    }
  }
}
