import 'dart:math';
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
  late List<GridVehicle> vehicles;
  late List<TruckSpec?> bays;
  late List<bool> bayUnlocked;
  late List<int> bayLoad;
  late List<Animal> queue;
  final List<Animal> waiting = [];

  int moves = 0;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _initLevel();
  }

  void _initLevel() {
    level = levels[widget.levelIndex];
    vehicles = List.generate(
      level.vehicles.length,
      (i) => GridVehicle(
        id: i,
        row: level.vehicles[i].row,
        col: level.vehicles[i].col,
        length: level.vehicles[i].length,
        dir: level.vehicles[i].dir,
        animal: level.vehicles[i].animal,
        isTruck: level.vehicles[i].isTruck,
        capacity: level.vehicles[i].capacity,
      ),
    );

    bayUnlocked = [true, true, true, false, false, false];
    bays = List<TruckSpec?>.filled(6, null);
    bayLoad = List<int>.filled(6, 0);

    for (int i = 0; i < level.initialBays.length && i < 3; i++) {
      bays[i] = level.initialBays[i];
    }

    queue = List<Animal>.from(level.queue);
    waiting.clear();
    moves = 0;
    _finished = false;
    _autoBoardWaiting();
  }

  void _restart() => setState(_initLevel);

  void _autoBoardWaiting() {
    bool changed = true;
    while (changed) {
      changed = false;
      for (int i = 0; i < 6; i++) {
        final t = bays[i];
        if (t == null || !bayUnlocked[i]) continue;
        while (bayLoad[i] < t.capacity) {
          final idx = waiting.indexOf(t.animal);
          if (idx == -1) break;
          waiting.removeAt(idx);
          bayLoad[i]++;
          changed = true;
          if (bayLoad[i] >= t.capacity) {
            bays[i] = null;
            bayLoad[i] = 0;
            moves++;
            break;
          }
        }
      }
    }
  }

  int? _freeBayIndex() {
    for (int i = 0; i < 6; i++) {
      if (bayUnlocked[i] && bays[i] == null) return i;
    }
    return null;
  }

  void _tapGridVehicle(GridVehicle v) {
    if (_finished || v.exited) return;

    final occupied = <int>{};
    for (final other in vehicles) {
      if (other.exited || other.id == v.id) continue;
      for (int i = 0; i < other.length; i++) {
        final r = other.dir == Direction.up || other.dir == Direction.down
            ? other.row + i
            : other.row;
        final c = other.dir == Direction.left || other.dir == Direction.right
            ? other.col + i
            : other.col;
        occupied.add(r * 100 + c);
      }
    }

    bool blocked = false;
    for (int i = 0; i < v.length; i++) {
      int r = v.dir == Direction.up || v.dir == Direction.down
          ? v.row + i
          : v.row;
      int c = v.dir == Direction.left || v.dir == Direction.right
          ? v.col + i
          : v.col;
      while (true) {
        r += v.dir.dr;
        c += v.dir.dc;
        if (r < 0 || r >= level.rows || c < 0 || c >= level.cols) break;
        if (occupied.contains(r * 100 + c)) {
          blocked = true;
          break;
        }
      }
      if (blocked) break;
    }

    if (blocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kendaraan terhalang!'),
          duration: Duration(milliseconds: 600),
        ),
      );
      return;
    }

    if (v.isTruck) {
      final bayIdx = _freeBayIndex();
      if (bayIdx == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Slot truk penuh! Selesaikan muatan truk dulu.'),
            duration: Duration(milliseconds: 800),
          ),
        );
        return;
      }
      setState(() {
        v.exited = true;
        bays[bayIdx] = TruckSpec(v.animal, v.capacity);
        bayLoad[bayIdx] = 0;
        moves++;
        _autoBoardWaiting();
      });
    } else {
      setState(() {
        v.exited = true;
        moves++;
      });
    }

    _checkState();
  }

  void _tapFrontAnimal() {
    if (_finished || queue.isEmpty) return;
    final animal = queue.first;

    for (int i = 0; i < 6; i++) {
      final t = bays[i];
      if (t != null && bayUnlocked[i] && t.animal == animal) {
        setState(() {
          queue.removeAt(0);
          bayLoad[i]++;
          moves++;
          if (bayLoad[i] >= t.capacity) {
            bays[i] = null;
            bayLoad[i] = 0;
          }
          _autoBoardWaiting();
        });
        _checkState();
        return;
      }
    }

    if (waiting.length < level.waitingSlots) {
      setState(() {
        queue.removeAt(0);
        waiting.add(animal);
        moves++;
        _autoBoardWaiting();
      });
      _checkState();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Antrian tunggu penuh!'),
          duration: Duration(milliseconds: 700),
        ),
      );
    }
  }

  void _tapWaiting(int idx) {
    if (_finished || idx >= waiting.length) return;
    final animal = waiting[idx];
    for (int i = 0; i < 6; i++) {
      final t = bays[i];
      if (t != null && bayUnlocked[i] && t.animal == animal) {
        setState(() {
          waiting.removeAt(idx);
          bayLoad[i]++;
          moves++;
          if (bayLoad[i] >= t.capacity) {
            bays[i] = null;
            bayLoad[i] = 0;
          }
          _autoBoardWaiting();
        });
        _checkState();
        return;
      }
    }
  }

  void _unlockBay(int i) {
    if (bayUnlocked[i]) return;
    setState(() {
      bayUnlocked[i] = true;
      moves++;
    });
  }

  void _useBoosterClearCar() {
    GridVehicle? target;
    for (final v in vehicles) {
      if (!v.exited && !v.isTruck) {
        target = v;
        break;
      }
    }
    target ??= vehicles.cast<GridVehicle?>().firstWhere(
          (v) => v != null && !v.exited,
          orElse: () => null,
        );
    if (target == null) return;
    final v = target;
    if (v.isTruck) {
      final bayIdx = _freeBayIndex();
      if (bayIdx != null) {
        setState(() {
          v.exited = true;
          bays[bayIdx] = TruckSpec(v.animal, v.capacity);
          bayLoad[bayIdx] = 0;
          moves++;
          _autoBoardWaiting();
        });
      }
    } else {
      setState(() {
        v.exited = true;
        moves++;
      });
    }
    _checkState();
  }

  void _useBoosterUnlock() {
    for (int i = 0; i < 6; i++) {
      if (!bayUnlocked[i]) {
        _unlockBay(i);
        return;
      }
    }
  }

  void _useBoosterSkipQueue() {
    if (queue.isEmpty) return;
    if (waiting.length < level.waitingSlots) {
      setState(() {
        waiting.add(queue.removeAt(0));
        moves++;
        _autoBoardWaiting();
      });
      _checkState();
    }
  }

  void _checkState() {
    final allVehiclesOut = vehicles.every((v) => v.exited);
    final allAnimalsOut = queue.isEmpty && waiting.isEmpty;

    if (allVehiclesOut && allAnimalsOut) {
      // Semua hewan sudah terangkut → truk sisa di bay otomatis berangkat
      setState(() {
        for (int i = 0; i < 6; i++) {
          bays[i] = null;
          bayLoad[i] = 0;
        }
      });
      _onWin();
      return;
    }

    final truck = bays.isNotEmpty ? _firstActiveBay() : null;
    if (truck != null && waiting.length >= level.waitingSlots) {
      final matchWaiting = waiting.contains(truck.animal);
      final matchFront = queue.isNotEmpty && queue.first == truck.animal;
      final anyBayMatch = _anyBayMatchesQueueFront();
      if (!matchWaiting && !matchFront && !anyBayMatch) {
        _onStuck();
      }
    }
  }

  TruckSpec? _firstActiveBay() {
    for (int i = 0; i < 6; i++) {
      if (bayUnlocked[i] && bays[i] != null) return bays[i];
    }
    return null;
  }

  bool _anyBayMatchesQueueFront() {
    if (queue.isEmpty) return false;
    final a = queue.first;
    for (int i = 0; i < 6; i++) {
      if (bayUnlocked[i] && bays[i] != null && bays[i]!.animal == a) {
        return true;
      }
    }
    return false;
  }

  Future<void> _onWin() async {
    if (_finished) return;
    _finished = true;
    await Storage.markCompleted(widget.levelIndex + 1);
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('🎉 Semua Hewan Terangkut!'),
        content: Text('Level selesai dalam $moves langkah.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dCtx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Level List'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dCtx).pop();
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
    if (_finished) return;
    _finished = true;
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('🚦 Macet Buntu!'),
        content: const Text(
            'Kandang tunggu penuh dan tidak ada hewan yang cocok dengan truk. Coba ulangi level.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dCtx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Level List'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dCtx).pop();
              _restart();
            },
            child: const Text('Ulangi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF93A5C4),
      body: SafeArea(
        child: Column(
          children: [
            _hud(),
            Expanded(
              flex: 25,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _tapFrontAnimal,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(painter: _Corral3DPainter(queue: queue)),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: _waitingTrayWidget(),
                    ),
                    Positioned(
                      bottom: 4,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: _hintPill(
                          queue.isEmpty
                              ? 'Antrian habis'
                              : 'Depan: ${queue.first.emoji} • Sisa ${queue.length} • Ketuk untuk keluarkan',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _boardingBaysWidget(),
            SizedBox(
              height: 24,
              child: CustomPaint(painter: _Road3DPainter()),
            ),
            Expanded(
              flex: 54,
              child: _trafficGridWidget(),
            ),
            _bottomBoostersWidget(),
          ],
        ),
      ),
    );
  }

  Widget _hud() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          _round3DButton(Icons.arrow_back_ios_new_rounded, () {
            Navigator.pop(context);
          }),
          const SizedBox(width: 8),
          _hud3DPill('LEVEL ${widget.levelIndex + 1}', Colors.white),
          const Spacer(),
          _hud3DPill('Langkah $moves', Colors.amberAccent),
          const SizedBox(width: 8),
          _round3DButton(Icons.refresh_rounded, _restart),
        ],
      ),
    );
  }

  Widget _hud3DPill(String text, Color accent) {
    return SizedBox(
      height: 30,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 3,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF10151D),
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2F3948), Color(0xFF1B212B)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white38, width: 1.2),
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _round3DButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 3,
              bottom: 0,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF10151D),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: 3,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF384252), Color(0xFF1F2630)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white38, width: 1.2),
                ),
                child: Icon(icon, color: Colors.white, size: 17),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hintPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.62),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _waitingTrayWidget() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFECEFF1), Color(0xFFB0BEC5)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white, width: 1.2),
          boxShadow: const [
            BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'TUNGGU',
              style: TextStyle(
                fontSize: 7.5,
                fontWeight: FontWeight.w900,
                color: Color(0xFF37474F),
              ),
            ),
            const SizedBox(width: 3),
            ...List.generate(level.waitingSlots, (i) {
              final has = i < waiting.length;
              final a = has ? waiting[i] : null;
              return GestureDetector(
                onTap: has ? () => _tapWaiting(i) : null,
                child: Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.symmetric(horizontal: 1.2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: has ? const Color(0xFFCFD8DC) : const Color(0xFF90A4AE),
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: has
                      ? CustomPaint(
                          painter: _Animal3DPainter(
                            animal: a!,
                            detailed: false,
                          ),
                        )
                      : null,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _boardingBaysWidget() {
    return Container(
      height: 102,
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFB5C3D8), Color(0xFF98A9C3)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: List.generate(6, _baySlotWidget),
      ),
    );
  }

  Widget _baySlotWidget(int i) {
    final unlocked = bayUnlocked[i];
    final truck = bays[i];
    final load = bayLoad[i];

    if (!unlocked) {
      return Expanded(
        flex: 8,
        child: GestureDetector(
          onTap: () => _unlockBay(i),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE3EAF4), Color(0xFFB8C4D6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black26, blurRadius: 4, offset: Offset(0, 3)),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'UNLOCK',
                  style: TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF4A5A70),
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 3),
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 2,
                        bottom: 0,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Color(0xFF1B5E20),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        bottom: 2,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const RadialGradient(
                              colors: [
                                Color(0xFF81C784),
                                Color(0xFF43A047),
                                Color(0xFF2E7D32),
                              ],
                              center: Alignment(-0.3, -0.3),
                              radius: 0.9,
                            ),
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white70, width: 1.2),
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.white, size: 15),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (truck == null) {
      return Expanded(
        flex: 11,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFC4D0E2), Color(0xFFA9B7CC)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white54, width: 1.5),
          ),
          child: CustomPaint(painter: _EmptyBayPainter()),
        ),
      );
    }

    return Expanded(
      flex: 11,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFDCE5F2), Color(0xFFB5C2D6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: truck.animal.primary.withOpacity(0.85), width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 3)),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _BayTruck3DPainter(
                  animal: truck.animal,
                  capacity: truck.capacity,
                  filled: load,
                ),
              ),
            ),
            Positioned(
              top: 2,
              left: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${truck.animal.emoji} $load/${truck.capacity}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _trafficGridWidget() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB8C7DE), Color(0xFF9FB0CC), Color(0xFF8FA2C0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.7), width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cell = min(constraints.maxWidth / level.cols,
                constraints.maxHeight / level.rows);
            return Center(
              child: SizedBox(
                width: cell * level.cols,
                height: cell * level.rows,
                child: CustomPaint(
                  painter: _GridFloor3DPainter(
                    rows: level.rows,
                    cols: level.cols,
                    cell: cell,
                  ),
                  child: Stack(
                    children: vehicles.where((v) => !v.exited).map((v) {
                      final isH =
                          v.dir == Direction.left || v.dir == Direction.right;
                      return Positioned(
                        left: v.col * cell + 1,
                        top: v.row * cell + 1,
                        width: (isH ? v.length : 1) * cell - 2,
                        height: (isH ? 1 : v.length) * cell - 2,
                        child: GestureDetector(
                          onTap: () => _tapGridVehicle(v),
                          child: CustomPaint(
                            painter: _GridVehicle3DPainter(
                              animal: v.animal,
                              dir: v.dir,
                              isTruck: v.isTruck,
                              capacity: v.capacity,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _bottomBoostersWidget() {
    return Container(
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFA8B8D2), Color(0xFF889AB8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Booster3DButton(
            emoji: '🚛',
            label: 'Keluar',
            onTap: _useBoosterClearCar,
          ),
          _Booster3DButton(
            emoji: '✈️',
            label: 'VIP',
            onTap: _useBoosterUnlock,
          ),
          _Booster3DButton(
            emoji: '🔀',
            label: 'Skip',
            onTap: _useBoosterSkipQueue,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// FIGURIN HEWAN 3D (Sphere + Extrusi + Wajah 3D)
// ============================================================
void drawAnimal3D(
  Canvas canvas,
  Offset c,
  double r,
  Animal animal, {
  bool detailed = true,
  bool highlight = false,
}) {
  if (r <= 0.5) return;

  canvas.drawOval(
    Rect.fromCenter(
        center: c + Offset(0, r * 0.72), width: r * 2.0, height: r * 0.66),
    Paint()
      ..color = Colors.black.withOpacity(0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.18),
  );

  canvas.drawCircle(
      c + Offset(0, r * 0.20), r * 0.98, Paint()..color = animal.dark);

  final bodyRect = Rect.fromCircle(center: c, radius: r);
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..shader = RadialGradient(
        colors: [
          Color.lerp(animal.primary, Colors.white, 0.62)!,
          animal.primary,
          animal.dark,
        ],
        stops: const [0.0, 0.48, 1.0],
        center: const Alignment(-0.36, -0.42),
        radius: 0.95,
      ).createShader(bodyRect),
  );

  canvas.drawCircle(
    c,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.0, r * 0.10)
      ..color = Colors.white.withOpacity(0.55),
  );

  canvas.drawOval(
    Rect.fromCenter(
        center: c + Offset(-r * 0.34, -r * 0.38),
        width: r * 0.62,
        height: r * 0.38),
    Paint()
      ..color = Colors.white.withOpacity(0.65)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, max(1.0, r * 0.10)),
  );

  if (!detailed || r < 5.5) {
    final er = max(0.8, r * 0.14);
    canvas.drawCircle(
        c + Offset(-r * 0.30, -r * 0.06), er, Paint()..color = Colors.black87);
    canvas.drawCircle(
        c + Offset(r * 0.30, -r * 0.06), er, Paint()..color = Colors.black87);
  } else {
    final eyeWhite = Paint()..color = Colors.white;
    final eyeDark = Paint()..color = const Color(0xFF1B1B1B);
    void eye(Offset p, double er) {
      canvas.drawCircle(p, er, eyeWhite);
      canvas.drawCircle(p + Offset(er * 0.15, er * 0.12), er * 0.58, eyeDark);
      canvas.drawCircle(p + Offset(-er * 0.18, -er * 0.2), er * 0.22, eyeWhite);
    }

    switch (animal) {
      case Animal.cow:
        final hornPaint = Paint()
          ..shader = const LinearGradient(
            colors: [Colors.white, Color(0xFFD7CCC8), Color(0xFF8D6E63)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bodyRect);
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(-r * 0.52, -r * 0.82),
                width: r * 0.42,
                height: r * 0.26),
            hornPaint);
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(r * 0.52, -r * 0.82),
                width: r * 0.42,
                height: r * 0.26),
            hornPaint);
        final earPaint = Paint()
          ..color = Color.lerp(animal.primary, Colors.white, 0.25)!;
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(-r * 0.86, -r * 0.28),
                width: r * 0.5,
                height: r * 0.3),
            earPaint);
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(r * 0.86, -r * 0.28),
                width: r * 0.5,
                height: r * 0.3),
            earPaint);
        final snoutRect = Rect.fromCenter(
            center: c + Offset(0, r * 0.40), width: r * 1.10, height: r * 0.68);
        canvas.drawOval(
            snoutRect,
            Paint()
              ..shader = const RadialGradient(
                colors: [Colors.white, Color(0xFFF5E6D3), Color(0xFFBCAAA4)],
                center: Alignment(-0.2, -0.3),
                radius: 1.0,
              ).createShader(snoutRect));
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(-r * 0.26, r * 0.42),
                width: r * 0.20,
                height: r * 0.26),
            Paint()..color = const Color(0xFF4E342E));
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(r * 0.26, r * 0.42),
                width: r * 0.20,
                height: r * 0.26),
            Paint()..color = const Color(0xFF4E342E));
        eye(c + Offset(-r * 0.34, r * 0.02), r * 0.18);
        eye(c + Offset(r * 0.34, r * 0.02), r * 0.18);
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(-r * 0.5, -r * 0.45),
                width: r * 0.35,
                height: r * 0.25),
            Paint()..color = animal.dark.withOpacity(0.35));
        break;

      case Animal.pig:
        final earPaint =
            Paint()..color = Color.lerp(animal.primary, Colors.white, 0.15)!;
        final earInner = Paint()..color = const Color(0xFFF06292);
        for (final s in [-1, 1]) {
          final ec = c + Offset(s * r * 0.55, -r * 0.72);
          final earPath = Path()
            ..moveTo(ec.dx - r * 0.25, ec.dy + r * 0.15)
            ..lineTo(ec.dx, ec.dy - r * 0.35)
            ..lineTo(ec.dx + r * 0.25, ec.dy + r * 0.15)
            ..close();
          canvas.drawPath(earPath, earPaint);
          canvas.drawCircle(ec + Offset(0, r * 0.02), r * 0.10, earInner);
        }
        final snoutRect = Rect.fromCenter(
            center: c + Offset(0, r * 0.34), width: r * 0.82, height: r * 0.58);
        canvas.drawOval(
            snoutRect,
            Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFFFFCDD2), Color(0xFFF48FB1)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(snoutRect));
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(-r * 0.20, r * 0.34),
                width: r * 0.16,
                height: r * 0.22),
            Paint()..color = const Color(0xFF880E4F));
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(r * 0.20, r * 0.34),
                width: r * 0.16,
                height: r * 0.22),
            Paint()..color = const Color(0xFF880E4F));
        eye(c + Offset(-r * 0.30, -r * 0.08), r * 0.17);
        eye(c + Offset(r * 0.30, -r * 0.08), r * 0.17);
        break;

      case Animal.sheep:
        final woolPositions = [
          Offset(-r * 0.62, -r * 0.62),
          Offset(-r * 0.25, -r * 0.82),
          Offset(r * 0.18, -r * 0.82),
          Offset(r * 0.62, -r * 0.60),
          Offset(-r * 0.82, -r * 0.22),
          Offset(r * 0.82, -r * 0.22),
          Offset(0, -r * 0.68),
        ];
        for (final wp in woolPositions) {
          final wr = r * 0.38;
          final rect = Rect.fromCircle(center: c + wp, radius: wr);
          canvas.drawCircle(c + wp + Offset(0, wr * 0.15), wr,
              Paint()..color = const Color(0xFFB0BEC5));
          canvas.drawCircle(
              c + wp,
              wr,
              Paint()
                ..shader = const RadialGradient(
                  colors: [Colors.white, Color(0xFFECEFF1), Color(0xFFB0BEC5)],
                  center: Alignment(-0.3, -0.3),
                  radius: 0.9,
                ).createShader(rect));
        }
        final faceRect = Rect.fromCenter(
            center: c + Offset(0, r * 0.16), width: r * 0.86, height: r * 0.92);
        canvas.drawOval(
            faceRect,
            Paint()
              ..shader = const RadialGradient(
                colors: [Color(0xFF546E7A), Color(0xFF37474F)],
                center: Alignment(-0.2, -0.3),
                radius: 1.0,
              ).createShader(faceRect));
        eye(c + Offset(-r * 0.24, r * 0.02), r * 0.16);
        eye(c + Offset(r * 0.24, r * 0.02), r * 0.16);
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(0, r * 0.32),
                width: r * 0.24,
                height: r * 0.18),
            Paint()..color = const Color(0xFF1B1B1B));
        break;

      case Animal.chicken:
        final combPaint = Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xFFFF5252), Color(0xFFB71C1C)],
            center: Alignment(-0.2, -0.3),
            radius: 1.0,
          ).createShader(
              Rect.fromCircle(center: c + Offset(0, -r * 0.8), radius: r * 0.4));
        for (final dx in [-0.28, 0.0, 0.28]) {
          canvas.drawCircle(
              c + Offset(r * dx, -r * 0.78 - (dx == 0 ? r * 0.12 : 0)),
              r * 0.20,
              combPaint);
        }
        final beakPath = Path()
          ..moveTo(c.dx - r * 0.30, c.dy + r * 0.22)
          ..lineTo(c.dx + r * 0.30, c.dy + r * 0.22)
          ..lineTo(c.dx, c.dy + r * 0.56)
          ..close();
        canvas.drawPath(
            beakPath,
            Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(Rect.fromCircle(
                  center: c + Offset(0, r * 0.35), radius: r * 0.4)));
        canvas.drawCircle(
            c + Offset(0, r * 0.55), r * 0.12, Paint()..color = const Color(0xFFD32F2F));
        eye(c + Offset(-r * 0.28, -r * 0.12), r * 0.17);
        eye(c + Offset(r * 0.28, -r * 0.12), r * 0.17);
        break;

      case Animal.horse:
        for (final off in [
          Offset(-r * 0.18, -r * 0.85),
          Offset(r * 0.15, -r * 0.82),
          Offset(r * 0.45, -r * 0.65),
          Offset(-r * 0.45, -r * 0.65)
        ]) {
          canvas.drawCircle(
              c + off, r * 0.28, Paint()..color = const Color(0xFF3E2723));
        }
        for (final s in [-1, 1]) {
          final ep = c + Offset(s * r * 0.48, -r * 0.78);
          canvas.drawOval(
              Rect.fromCenter(
                  center: ep, width: r * 0.24, height: r * 0.44),
              Paint()..color = animal.dark);
        }
        final muzzleRect = Rect.fromCenter(
            center: c + Offset(0, r * 0.52), width: r * 0.68, height: r * 0.82);
        canvas.drawOval(
            muzzleRect,
            Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFFD7CCC8), Color(0xFF8D6E63)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(muzzleRect));
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(-r * 0.16, r * 0.68),
                width: r * 0.14,
                height: r * 0.20),
            Paint()..color = const Color(0xFF3E2723));
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(r * 0.16, r * 0.68),
                width: r * 0.14,
                height: r * 0.20),
            Paint()..color = const Color(0xFF3E2723));
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(0, -r * 0.15),
                width: r * 0.24,
                height: r * 0.7),
            Paint()..color = Colors.white.withOpacity(0.75));
        eye(c + Offset(-r * 0.34, -r * 0.08), r * 0.17);
        eye(c + Offset(r * 0.34, -r * 0.08), r * 0.17);
        break;

      case Animal.duck:
        final billRect = Rect.fromCenter(
            center: c + Offset(0, r * 0.34), width: r * 1.08, height: r * 0.46);
        canvas.drawOval(
            billRect,
            Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFFFFE082), Color(0xFFFF8F00), Color(0xFFEF6C00)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(billRect));
        canvas.drawLine(
            Offset(c.dx - r * 0.45, c.dy + r * 0.34),
            Offset(c.dx + r * 0.45, c.dy + r * 0.34),
            Paint()
              ..color = const Color(0xFFBF360C)
              ..strokeWidth = max(0.7, r * 0.05));
        eye(c + Offset(-r * 0.30, -r * 0.16), r * 0.17);
        eye(c + Offset(r * 0.30, -r * 0.16), r * 0.17);
        break;

      case Animal.cat:
        for (final s in [-1, 1]) {
          final base = c + Offset(s * r * 0.5, -r * 0.5);
          final earPath = Path()
            ..moveTo(base.dx - s * r * 0.28, base.dy + r * 0.30)
            ..lineTo(base.dx, base.dy - r * 0.48)
            ..lineTo(base.dx + s * r * 0.28, base.dy + r * 0.30)
            ..close();
          canvas.drawPath(earPath, Paint()..color = animal.primary);
          final innerPath = Path()
            ..moveTo(base.dx - s * r * 0.12, base.dy + r * 0.16)
            ..lineTo(base.dx, base.dy - r * 0.24)
            ..lineTo(base.dx + s * r * 0.12, base.dy + r * 0.16)
            ..close();
          canvas.drawPath(innerPath, Paint()..color = Colors.pink.shade200);
        }
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(0, r * 0.35),
                width: r * 0.82,
                height: r * 0.55),
            Paint()..color = Color.lerp(animal.primary, Colors.white, 0.65)!);
        final nose = Path()
          ..moveTo(c.dx - r * 0.10, c.dy + r * 0.26)
          ..lineTo(c.dx + r * 0.10, c.dy + r * 0.26)
          ..lineTo(c.dx, c.dy + r * 0.40)
          ..close();
        canvas.drawPath(nose, Paint()..color = Colors.pinkAccent.shade700);
        final wpaint = Paint()
          ..color = Colors.white.withOpacity(0.85)
          ..strokeWidth = max(0.6, r * 0.04);
        for (final s in [-1, 1]) {
          canvas.drawLine(c + Offset(s * r * 0.38, r * 0.30),
              c + Offset(s * r * 0.92, r * 0.20), wpaint);
          canvas.drawLine(c + Offset(s * r * 0.38, r * 0.36),
              c + Offset(s * r * 0.95, r * 0.38), wpaint);
          canvas.drawLine(c + Offset(s * r * 0.38, r * 0.42),
              c + Offset(s * r * 0.90, r * 0.56), wpaint);
        }
        eye(c + Offset(-r * 0.30, -r * 0.05), r * 0.18);
        eye(c + Offset(r * 0.30, -r * 0.05), r * 0.18);
        break;

      case Animal.dog:
        for (final s in [-1, 1]) {
          final earRect = Rect.fromCenter(
              center: c + Offset(s * r * 0.76, -r * 0.10),
              width: r * 0.44,
              height: r * 0.92);
          canvas.drawOval(
              earRect,
              Paint()
                ..shader = LinearGradient(
                  colors: [animal.dark, animal.dark.withOpacity(0.7)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ).createShader(earRect));
        }
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(0, r * 0.38),
                width: r * 0.88,
                height: r * 0.66),
            Paint()..color = Color.lerp(animal.primary, Colors.white, 0.62)!);
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(0, r * 0.24),
                width: r * 0.32,
                height: r * 0.24),
            Paint()..color = Colors.black87);
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(-r * 0.08, r * 0.21),
                width: r * 0.08,
                height: r * 0.05),
            Paint()..color = Colors.white54);
        canvas.drawOval(
            Rect.fromCenter(
                center: c + Offset(0, r * 0.56),
                width: r * 0.24,
                height: r * 0.22),
            Paint()..color = Colors.redAccent.shade100);
        eye(c + Offset(-r * 0.30, -r * 0.08), r * 0.17);
        eye(c + Offset(r * 0.30, -r * 0.08), r * 0.17);
        break;
    }
  }

  if (highlight) {
    canvas.drawCircle(
      c,
      r * 1.22,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(2.0, r * 0.18)
        ..color = Colors.amberAccent
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );
  }
}

class _Animal3DPainter extends CustomPainter {
  final Animal animal;
  final bool detailed;
  _Animal3DPainter({required this.animal, this.detailed = true});

  @override
  void paint(Canvas canvas, Size size) {
    drawAnimal3D(
      canvas,
      Offset(size.width / 2, size.height * 0.52),
      min(size.width, size.height) * 0.40,
      animal,
      detailed: detailed,
    );
  }

  @override
  bool shouldRepaint(covariant _Animal3DPainter old) =>
      old.animal != animal || old.detailed != detailed;
}

class _QueuedAnimalDraw {
  final Animal animal;
  final Offset pos;
  final bool isFront;
  _QueuedAnimalDraw(this.animal, this.pos, this.isFront);
}

// ============================================================
// CORRAL 3D (Atas): Peternakan, Jalur Melengkung, Hewan 3D
// ============================================================
class _Corral3DPainter extends CustomPainter {
  final List<Animal> queue;
  _Corral3DPainter({required this.queue});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgRect = Offset.zero & size;
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF8BC34A), Color(0xFF558B2F), Color(0xFF33691E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(bgRect),
    );

    // 3D hills
    final hillPath = Path()
      ..moveTo(0, h * 0.24)
      ..quadraticBezierTo(w * 0.22, h * 0.02, w * 0.45, h * 0.18)
      ..quadraticBezierTo(w * 0.68, h * 0.0, w, h * 0.24)
      ..lineTo(w, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(
      hillPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF9CCC65), Color(0xFF689F38)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.35)),
    );

    final cx = w * 0.5;
    final cy = h * 0.36;
    final rx = w * 0.36;
    final ry = h * 0.29;
    final exitY = h * 0.90;
    final chuteTopY = cy + ry;

    // Centerline path
    final centerPath = Path()
      ..moveTo(cx, exitY)
      ..lineTo(cx, chuteTopY);
    const loopSteps = 48;
    for (int i = 1; i <= loopSteps; i++) {
      double u = i / loopSteps;
      double angle = pi / 2 + u * (2 * pi - 0.35);
      centerPath.lineTo(cx + cos(angle) * rx, cy + sin(angle) * ry);
    }

    // 3D track shadow & curb
    canvas.drawPath(
      centerPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 56
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = Colors.black.withOpacity(0.25),
    );
    canvas.save();
    canvas.translate(0, 5);
    canvas.drawPath(
      centerPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 52
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF455A64),
    );
    canvas.restore();
    canvas.drawPath(
      centerPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 48
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFCFD8DC),
    );
    canvas.drawPath(
      centerPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 40
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [Color(0xFFE6C280), Color(0xFFC8A165), Color(0xFFA87F4A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(bgRect),
    );

    // Center island 3D
    final islandCenter = Offset(cx, cy);
    final islandRect = Rect.fromCenter(
      center: islandCenter,
      width: (rx - w * 0.11) * 2,
      height: (ry - h * 0.09) * 2,
    );
    canvas.drawOval(
      islandRect.shift(const Offset(0, 8)),
      Paint()
        ..color = Colors.black.withOpacity(0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawOval(
      islandRect.translate(0, 6),
      Paint()..color = const Color(0xFF6D4C41),
    );
    canvas.drawOval(
      islandRect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFAED581), Color(0xFF7CB342), Color(0xFF33691E)],
          center: Alignment(-0.2, -0.3),
          radius: 1.0,
        ).createShader(islandRect),
    );
    canvas.drawOval(
      islandRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = Colors.white.withOpacity(0.8),
    );

    // 3D decorations on island
    _drawHayBale(
        canvas,
        Offset(islandCenter.dx - islandRect.width * 0.22,
            islandCenter.dy + islandRect.height * 0.10),
        11);
    _drawHayBale(
        canvas,
        Offset(islandCenter.dx + islandRect.width * 0.15,
            islandCenter.dy - islandRect.height * 0.12),
        9);
    _drawPumpkin(
        canvas,
        Offset(islandCenter.dx - islandRect.width * 0.05,
            islandCenter.dy + islandRect.height * 0.22),
        10);
    _drawBush3D(
        canvas,
        Offset(islandCenter.dx + islandRect.width * 0.25,
            islandCenter.dy + islandRect.height * 0.15),
        12);
    _drawBush3D(
        canvas,
        Offset(islandCenter.dx - islandRect.width * 0.28,
            islandCenter.dy - islandRect.height * 0.18),
        9);

    // Outer 3D scenery
    _drawTree3D(canvas, Offset(w * 0.08, h * 0.20), 18);
    _drawTree3D(canvas, Offset(w * 0.92, h * 0.18), 17);
    _drawPumpkin(canvas, Offset(w * 0.07, h * 0.78), 12);
    _drawPumpkin(canvas, Offset(w * 0.93, h * 0.76), 11);
    _drawBush3D(canvas, Offset(w * 0.13, h * 0.58), 12);
    _drawBush3D(canvas, Offset(w * 0.87, h * 0.56), 12);

    // Exit 3D chevrons
    for (int k = 0; k < 2; k++) {
      final y0 = exitY - 6 + k * 9;
      final chevron = Path()
        ..moveTo(cx - 18, y0)
        ..lineTo(cx, y0 + 12)
        ..lineTo(cx + 18, y0)
        ..lineTo(cx + 18, y0 + 5)
        ..lineTo(cx, y0 + 17)
        ..lineTo(cx - 18, y0 + 5)
        ..close();
      canvas.drawPath(
          chevron,
          Paint()
            ..color = Colors.amberAccent.withOpacity(0.85 - k * 0.35));
    }

    // Build queue points & draw 3D animals
    final points = _buildCorralPoints(
      size,
      cx,
      cy,
      rx,
      ry,
      exitY,
      chuteTopY,
      queue.length,
    );
    final visibleCount = min(queue.length, points.length);
    final toDraw = <_QueuedAnimalDraw>[];
    for (int i = 0; i < visibleCount; i++) {
      toDraw.add(_QueuedAnimalDraw(queue[i], points[i], i == 0));
    }
    toDraw.sort((a, b) => a.pos.dy.compareTo(b.pos.dy));

    for (final d in toDraw) {
      final isFront = d.isFront;
      drawAnimal3D(
        canvas,
        d.pos,
        isFront ? 13.0 : 9.5,
        d.animal,
        highlight: isFront,
      );
      if (isFront) {
        final arrowPath = Path()
          ..moveTo(d.pos.dx, d.pos.dy - 20)
          ..lineTo(d.pos.dx - 7, d.pos.dy - 30)
          ..lineTo(d.pos.dx - 2.5, d.pos.dy - 30)
          ..lineTo(d.pos.dx - 2.5, d.pos.dy - 37)
          ..lineTo(d.pos.dx + 2.5, d.pos.dy - 37)
          ..lineTo(d.pos.dx + 2.5, d.pos.dy - 30)
          ..lineTo(d.pos.dx + 7, d.pos.dy - 30)
          ..close();
        canvas.drawPath(
          arrowPath.shift(const Offset(0, 2)),
          Paint()
            ..color = Colors.black38
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
        );
        canvas.drawPath(
          arrowPath,
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFFFFF8D), Color(0xFFFF6F00)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ).createShader(Rect.fromCircle(
                center: Offset(d.pos.dx, d.pos.dy - 28), radius: 12)),
        );
      }
    }
  }

  List<Offset> _buildCorralPoints(
    Size size,
    double cx,
    double cy,
    double rx,
    double ry,
    double exitY,
    double chuteTopY,
    int queueLen,
  ) {
    final pairsNeeded = (queueLen + 1) ~/ 2;
    if (pairsNeeded == 0) return [];

    final dense = <Offset>[];
    const chuteN = 40;
    for (int i = 0; i < chuteN; i++) {
      double u = i / (chuteN - 1);
      dense.add(Offset(cx, exitY - u * (exitY - chuteTopY)));
    }
    const loopN = 200;
    for (int i = 1; i <= loopN; i++) {
      double u = i / loopN;
      double angle = pi / 2 + u * (2 * pi - 0.35);
      dense.add(Offset(cx + cos(angle) * rx, cy + sin(angle) * ry));
    }

    final cum = <double>[0];
    for (int i = 1; i < dense.length; i++) {
      cum.add(cum.last + (dense[i] - dense[i - 1]).distance);
    }
    final totalLen = cum.last;
    final spacing = min(27.0, totalLen / max(1, pairsNeeded));

    final points = <Offset>[];
    int denseIdx = 0;
    for (int p = 0; p < pairsNeeded; p++) {
      double targetS = p * spacing;
      while (denseIdx < cum.length - 2 && cum[denseIdx + 1] < targetS) {
        denseIdx++;
      }
      double segLen = cum[denseIdx + 1] - cum[denseIdx];
      double t = segLen > 0
          ? ((targetS - cum[denseIdx]) / segLen).clamp(0.0, 1.0)
          : 0.0;
      final pos = Offset.lerp(dense[denseIdx], dense[denseIdx + 1], t)!;
      final tangent = dense[denseIdx + 1] - dense[denseIdx];
      final tlen = tangent.distance;
      final normal = tlen > 0
          ? Offset(-tangent.dy / tlen, tangent.dx / tlen)
          : const Offset(1, 0);
      final lateral = min(11.0, max(7.0, spacing * 0.36));
      points.add(pos + normal * lateral);
      points.add(pos - normal * lateral);
    }
    return points;
  }

  void _drawTree3D(Canvas canvas, Offset base, double scale) {
    canvas.drawOval(
      Rect.fromCenter(
          center: base + Offset(0, scale * 0.25),
          width: scale * 1.6,
          height: scale * 0.5),
      Paint()
        ..color = Colors.black.withOpacity(0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, scale * 0.15),
    );
    final trunkRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(base.dx - scale * 0.18, base.dy - scale * 0.9,
          scale * 0.36, scale * 1.0),
      Radius.circular(scale * 0.1),
    );
    canvas.drawRRect(
        trunkRect,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF8D6E63), Color(0xFF4E342E)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(trunkRect.outerRect));
    final centers = [
      Offset(base.dx, base.dy - scale * 1.5),
      Offset(base.dx - scale * 0.45, base.dy - scale * 1.15),
      Offset(base.dx + scale * 0.45, base.dy - scale * 1.15),
      Offset(base.dx, base.dy - scale * 0.95),
    ];
    for (final c in centers) {
      final r = scale * 0.55;
      final rect = Rect.fromCircle(center: c, radius: r);
      canvas.drawCircle(
          c + Offset(0, r * 0.2), r * 0.98, Paint()..color = const Color(0xFF1B5E20));
      canvas.drawCircle(
          c,
          r,
          Paint()
            ..shader = const RadialGradient(
              colors: [Color(0xFFC5E1A5), Color(0xFF4CAF50), Color(0xFF2E7D32)],
              center: Alignment(-0.3, -0.4),
              radius: 0.95,
            ).createShader(rect));
      canvas.drawOval(
        Rect.fromCenter(
            center: c + Offset(-r * 0.32, -r * 0.35),
            width: r * 0.55,
            height: r * 0.32),
        Paint()
          ..color = Colors.white.withOpacity(0.45)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
  }

  void _drawBush3D(Canvas canvas, Offset base, double scale) {
    canvas.drawOval(
      Rect.fromCenter(
          center: base + Offset(0, scale * 0.2),
          width: scale * 1.4,
          height: scale * 0.45),
      Paint()..color = Colors.black26,
    );
    final centers = [
      base + Offset(0, -scale * 0.25),
      base + Offset(-scale * 0.38, -scale * 0.05),
      base + Offset(scale * 0.38, -scale * 0.05),
    ];
    for (final c in centers) {
      final r = scale * 0.46;
      final rect = Rect.fromCircle(center: c, radius: r);
      canvas.drawCircle(
          c + Offset(0, r * 0.2), r * 0.98, Paint()..color = const Color(0xFF1B5E20));
      canvas.drawCircle(
          c,
          r,
          Paint()
            ..shader = const RadialGradient(
              colors: [Color(0xFFAED581), Color(0xFF558B2F), Color(0xFF2E7D32)],
              center: Alignment(-0.3, -0.3),
              radius: 0.95,
            ).createShader(rect));
    }
  }

  void _drawPumpkin(Canvas canvas, Offset base, double scale) {
    canvas.drawOval(
      Rect.fromCenter(
          center: base + Offset(0, scale * 0.65),
          width: scale * 1.3,
          height: scale * 0.45),
      Paint()..color = Colors.black26,
    );
    final rect = Rect.fromCircle(center: base, radius: scale);
    canvas.drawCircle(
        base + Offset(0, scale * 0.15), scale, Paint()..color = const Color(0xFFBF360C));
    canvas.drawCircle(
        base,
        scale,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xFFFFB74D), Color(0xFFFF7043), Color(0xFFBF360C)],
            center: Alignment(-0.3, -0.3),
            radius: 0.95,
          ).createShader(rect));
    canvas.drawOval(
      Rect.fromCenter(
          center: base + Offset(0, -scale * 0.95),
          width: scale * 0.22,
          height: scale * 0.38),
      Paint()..color = const Color(0xFF2E7D32),
    );
  }

  void _drawHayBale(Canvas canvas, Offset base, double scale) {
    canvas.drawOval(
      Rect.fromCenter(
          center: base + Offset(0, scale * 0.55),
          width: scale * 1.3,
          height: scale * 0.4),
      Paint()..color = Colors.black26,
    );
    final rect = Rect.fromCircle(center: base, radius: scale);
    canvas.drawCircle(
        base + Offset(0, scale * 0.15), scale, Paint()..color = const Color(0xFF8D6E00));
    canvas.drawCircle(
        base,
        scale,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xFFFFE082), Color(0xFFF9A825), Color(0xFFB28704)],
            center: Alignment(-0.3, -0.3),
            radius: 0.95,
          ).createShader(rect));
    canvas.drawArc(
      Rect.fromCircle(center: base, radius: scale * 0.65),
      0.2,
      4.5,
      false,
      Paint()
        ..color = const Color(0xFF8D6E00).withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, scale * 0.12),
    );
  }

  @override
  bool shouldRepaint(covariant _Corral3DPainter old) =>
      old.queue.length != queue.length;
}

// ============================================================
// TRUK 3D DI SLOT MUAT (Isometrik, Bak 2 Baris Slot Hewan)
// ============================================================
class _BayTruck3DPainter extends CustomPainter {
  final Animal animal;
  final int capacity;
  final int filled;

  _BayTruck3DPainter({
    required this.animal,
    required this.capacity,
    required this.filled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.rotate(-0.16);
    canvas.translate(-w / 2, -h / 2);

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.84),
          width: w * 0.9,
          height: h * 0.24),
      Paint()
        ..color = Colors.black.withOpacity(0.38)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Chassis 3D
    final chassis = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.66, w * 0.84, h * 0.16),
      const Radius.circular(5),
    );
    canvas.drawRRect(chassis, Paint()..color = const Color(0xFF263238));

    // Cargo box
    final cargoLeft = w * 0.06;
    final cargoTop = h * 0.22;
    final cargoW = w * 0.62;
    final cargoH = h * 0.48;

    // Extrusion
    final cargoSide = RRect.fromRectAndRadius(
      Rect.fromLTWH(cargoLeft + 3, cargoTop + 7, cargoW, cargoH),
      const Radius.circular(6),
    );
    canvas.drawRRect(cargoSide, Paint()..color = animal.dark.withOpacity(0.9));

    // Main face
    final cargoRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cargoLeft, cargoTop, cargoW, cargoH),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      cargoRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(animal.primary, Colors.white, 0.3)!,
            animal.primary,
            animal.dark,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(cargoRect.outerRect),
    );
    canvas.drawRRect(
      cargoRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = Colors.white.withOpacity(0.7),
    );

    // Roof white trim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cargoLeft + 2, cargoTop + 2, cargoW - 4, cargoH * 0.14),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.white.withOpacity(0.88),
    );

    // Cargo slots (2 rows if capacity > 4)
    final innerLeft = cargoLeft + 4;
    final innerTop = cargoTop + cargoH * 0.20;
    final innerW = cargoW - 8;
    final innerH = cargoH * 0.74;
    final rows = capacity <= 4 ? 1 : 2;
    final cols = (capacity / rows).ceil();
    final slotW = innerW / cols;
    final slotH = innerH / rows;

    for (int i = 0; i < capacity; i++) {
      final row = i ~/ cols;
      final col = i % cols;
      final sx = innerLeft + col * slotW + 1;
      final sy = innerTop + row * slotH + 1;
      final sw = slotW - 2;
      final sh = slotH - 2;
      final slotRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(sx, sy, sw, sh),
        const Radius.circular(3),
      );
      canvas.drawRRect(slotRect, Paint()..color = Colors.black.withOpacity(0.35));
      canvas.drawRRect(
        slotRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = Colors.white.withOpacity(0.65),
      );

      final isFilled = i < filled;
      if (isFilled) {
        drawAnimal3D(
          canvas,
          Offset(sx + sw / 2, sy + sh / 2),
          min(sw, sh) * 0.42,
          animal,
          detailed: min(sw, sh) > 11,
        );
      }
    }

    // Cab
    final cabLeft = cargoLeft + cargoW - 2;
    final cabTop = cargoTop + cargoH * 0.06;
    final cabW = w * 0.26;
    final cabH = cargoH * 0.88;

    final cabSide = RRect.fromRectAndRadius(
      Rect.fromLTWH(cabLeft + 3, cabTop + 6, cabW, cabH),
      const Radius.circular(7),
    );
    canvas.drawRRect(cabSide, Paint()..color = animal.dark.withOpacity(0.92));

    final cabRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cabLeft, cabTop, cabW, cabH),
      const Radius.circular(7),
    );
    canvas.drawRRect(
      cabRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(animal.primary, Colors.white, 0.35)!,
            animal.primary,
            animal.dark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(cabRect.outerRect),
    );
    canvas.drawRRect(
      cabRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = Colors.white.withOpacity(0.75),
    );

    // Windshield
    final wsPath = Path()
      ..moveTo(cabLeft + cabW * 0.22, cabTop + cabH * 0.14)
      ..lineTo(cabLeft + cabW * 0.88, cabTop + cabH * 0.18)
      ..lineTo(cabLeft + cabW * 0.82, cabTop + cabH * 0.58)
      ..lineTo(cabLeft + cabW * 0.22, cabTop + cabH * 0.54)
      ..close();
    canvas.drawPath(
      wsPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE1F5FE), Color(0xFF4FC3F7), Color(0xFF0288D1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(cabLeft, cabTop, cabW, cabH)),
    );
    canvas.drawPath(
      wsPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = Colors.white.withOpacity(0.85),
    );

    // Headlight glow
    final lightCenter =
        Offset(cabLeft + cabW * 0.88, cabTop + cabH * 0.82);
    canvas.drawCircle(
      lightCenter,
      h * 0.10,
      Paint()
        ..color = Colors.yellowAccent.withOpacity(0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(
        lightCenter, h * 0.045, Paint()..color = Colors.yellowAccent);

    // Wheels 3D
    final wr = h * 0.105;
    void wheel(double wx) {
      final cy = h * 0.79;
      canvas.drawCircle(Offset(wx + 1.5, cy + 2), wr,
          Paint()..color = Colors.black45);
      canvas.drawCircle(Offset(wx, cy), wr, Paint()..color = const Color(0xFF1B1B1B));
      canvas.drawCircle(
          Offset(wx, cy), wr * 0.55, Paint()..color = const Color(0xFFB0BEC5));
      canvas.drawCircle(
          Offset(wx, cy), wr * 0.25, Paint()..color = const Color(0xFF455A64));
      canvas.drawCircle(Offset(wx - wr * 0.16, cy - wr * 0.16), wr * 0.12,
          Paint()..color = Colors.white70);
    }

    wheel(cargoLeft + cargoW * 0.22);
    if (capacity >= 5) wheel(cargoLeft + cargoW * 0.58);
    wheel(cabLeft + cabW * 0.45);

    // Exhaust pipe / roof bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cabLeft + cabW * 0.15, cabTop - 3, cabW * 0.55, 4),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF37474F),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BayTruck3DPainter old) =>
      old.animal != animal ||
      old.capacity != capacity ||
      old.filled != filled;
}

class _EmptyBayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(6, 8, w - 12, h - 16), const Radius.circular(8));
    canvas.drawRRect(r, Paint()..color = Colors.black.withOpacity(0.12));
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(w * 0.25, h * 0.5), Offset(w * 0.75, h * 0.5), paint);
    final arrow = Path()
      ..moveTo(w * 0.70, h * 0.40)
      ..lineTo(w * 0.82, h * 0.50)
      ..lineTo(w * 0.70, h * 0.60);
    canvas.drawPath(arrow, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================
// KENDARAAN 3D DI GRID KEMACETAN (Extrusi, Kaca, Roda, Panah 3D)
// ============================================================
class _GridVehicle3DPainter extends CustomPainter {
  final Animal animal;
  final Direction dir;
  final bool isTruck;
  final int capacity;

  _GridVehicle3DPainter({
    required this.animal,
    required this.dir,
    required this.isTruck,
    required this.capacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);

    double angle;
    Size logical;
    switch (dir) {
      case Direction.right:
        angle = 0;
        logical = Size(size.width, size.height);
        break;
      case Direction.left:
        angle = pi;
        logical = Size(size.width, size.height);
        break;
      case Direction.down:
        angle = pi / 2;
        logical = Size(size.height, size.width);
        break;
      case Direction.up:
        angle = -pi / 2;
        logical = Size(size.height, size.width);
        break;
    }

    canvas.rotate(angle);
    final w = logical.width;
    final h = logical.height;
    final left = -w / 2;
    final top = -h / 2;

    final bodyRect = Rect.fromLTWH(left, top, w, h);
    final bodyRRect =
        RRect.fromRectAndRadius(bodyRect, Radius.circular(h * 0.24));

    // Ground shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bodyRect.shift(Offset(0, h * 0.15)),
        Radius.circular(h * 0.24),
      ),
      Paint()
        ..color = Colors.black.withOpacity(0.33)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.08),
    );

    // 3D extrusion bottom
    final extrude = h * 0.13;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bodyRect.shift(Offset(0, extrude)),
        Radius.circular(h * 0.24),
      ),
      Paint()..color = animal.dark,
    );

    // Main body glossy
    canvas.drawRRect(
      bodyRRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(animal.primary, Colors.white, 0.45)!,
            animal.primary,
            animal.dark,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(bodyRect),
    );

    // White rim highlight
    canvas.drawRRect(
      bodyRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, h * 0.06)
        ..color = Colors.white.withOpacity(0.8),
    );

    // Roof bevel panel
    final roofRect = bodyRect.deflate(h * 0.14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(roofRect, Radius.circular(h * 0.18)),
      Paint()
        ..shader = LinearGradient(
          colors: [Colors.white.withOpacity(0.28), Colors.transparent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(roofRect),
    );

    // Side windows along bottom side
    final sideWindows = isTruck ? 3 : 2;
    for (int i = 0; i < sideWindows; i++) {
      final x = left + w * 0.16 + i * w * 0.16;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, top + h * 0.68, w * 0.12, h * 0.14),
          Radius.circular(h * 0.04),
        ),
        Paint()..color = const Color(0xFFB3E5FC).withOpacity(0.92),
      );
    }

    // Windshield at front (right side)
    final ws = RRect.fromRectAndRadius(
      Rect.fromLTWH(left + w * 0.78, top + h * 0.18, w * 0.11, h * 0.64),
      Radius.circular(h * 0.10),
    );
    canvas.drawRRect(
      ws,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE1F5FE), Color(0xFF4FC3F7), Color(0xFF0277BD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(ws.outerRect),
    );
    canvas.drawRRect(
      ws,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white,
    );
    final glarePath = Path()
      ..moveTo(left + w * 0.80, top + h * 0.22)
      ..lineTo(left + w * 0.84, top + h * 0.22)
      ..lineTo(left + w * 0.81, top + h * 0.62)
      ..lineTo(left + w * 0.78, top + h * 0.62)
      ..close();
    canvas.drawPath(
        glarePath, Paint()..color = Colors.white.withOpacity(0.55));

    // Wheels on bottom edge
    void wheel(double x) {
      final c = Offset(left + x, top + h * 0.96);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c + Offset(0, h * 0.05), width: h * 0.42, height: h * 0.20),
          Radius.circular(h * 0.08),
        ),
        Paint()..color = Colors.black87,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: h * 0.30, height: h * 0.14),
          Radius.circular(h * 0.06),
        ),
        Paint()..color = const Color(0xFF90A4AE),
      );
    }

    wheel(w * 0.18);
    wheel(w * 0.74);
    if (isTruck && w > h * 2.2) wheel(w * 0.48);

    // Roof 3D arrow
    final arrowCenterX = isTruck ? left + w * 0.56 : left + w * 0.46;
    final arrowCenterY = top + h * 0.46;
    final arrowLen = min(w * 0.34, h * 0.56);
    final arrowHalfW = h * 0.30;

    Path buildArrow(double cx, double cy, double len, double halfW) {
      return Path()
        ..moveTo(cx - len * 0.5, cy - halfW * 0.55)
        ..lineTo(cx + len * 0.12, cy - halfW * 0.55)
        ..lineTo(cx + len * 0.12, cy - halfW)
        ..lineTo(cx + len * 0.5, cy)
        ..lineTo(cx + len * 0.12, cy + halfW)
        ..lineTo(cx + len * 0.12, cy + halfW * 0.55)
        ..lineTo(cx - len * 0.5, cy + halfW * 0.55)
        ..close();
    }

    final aPath = buildArrow(arrowCenterX, arrowCenterY, arrowLen, arrowHalfW);
    canvas.drawPath(
        aPath.shift(Offset(0, h * 0.11)), Paint()..color = Colors.black45);
    canvas.drawPath(
        aPath.shift(Offset(0, h * 0.05)),
        Paint()..color = animal.dark.withOpacity(0.85));
    canvas.drawPath(
      aPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Colors.white, Color(0xFFECEFF1)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCenter(
            center: Offset(arrowCenterX, arrowCenterY),
            width: arrowLen,
            height: arrowHalfW * 2)),
    );
    canvas.drawPath(
      aPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withOpacity(0.9),
    );

    // If truck: small 3D animal head + light bar
    if (isTruck && capacity > 0) {
      drawAnimal3D(
        canvas,
        Offset(left + w * 0.18, top + h * 0.50),
        h * 0.26,
        animal,
        detailed: false,
      );
      // Amber roof light bar
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left + w * 0.66, top + h * 0.08, w * 0.08, h * 0.10),
          const Radius.circular(2),
        ),
        Paint()..color = Colors.amberAccent,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GridVehicle3DPainter old) =>
      old.animal != animal ||
      old.dir != dir ||
      old.isTruck != isTruck ||
      old.capacity != capacity;
}

// ============================================================
// LANTAI PARKIR 3D DI GRID
// ============================================================
class _GridFloor3DPainter extends CustomPainter {
  final int rows, cols;
  final double cell;
  _GridFloor3DPainter({
    required this.rows,
    required this.cols,
    required this.cell,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(
        Offset.zero & size, const Radius.circular(12));
    canvas.drawRRect(
        outer, Paint()..color = const Color(0xFF8FA1BD).withOpacity(0.55));

    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.16)
      ..strokeWidth = 1;
    for (int r = 0; r <= rows; r++) {
      final y = r * cell;
      canvas.drawLine(Offset(0, y), Offset(cols * cell, y), linePaint);
    }
    for (int c = 0; c <= cols; c++) {
      final x = c * cell;
      canvas.drawLine(Offset(x, 0), Offset(x, rows * cell), linePaint);
    }

    final inner = RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(2), const Radius.circular(10));
    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withOpacity(0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _GridFloor3DPainter old) =>
      old.rows != rows || old.cols != cols || old.cell != cell;
}

// ============================================================
// JALAN ASPAL 3D PEMBATAS
// ============================================================
class _Road3DPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(0, 2, w, h - 4),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF6D788D), Color(0xFF4B5568), Color(0xFF3A4354)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    canvas.drawRect(
        Rect.fromLTWH(0, 0, w, 3),
        Paint()..color = Colors.white.withOpacity(0.45));
    canvas.drawRect(
        Rect.fromLTWH(0, h - 5, w, 5),
        Paint()..color = Colors.black.withOpacity(0.35));
    canvas.drawRect(
        Rect.fromLTWH(0, h - 6, w, 2),
        Paint()..color = const Color(0xFF90A4AE));

    final lineY = h * 0.50;
    for (double x = -10; x < w; x += 34) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x, lineY + 1.5, 20, 4.5), const Radius.circular(2)),
        Paint()..color = Colors.black38,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x, lineY, 20, 4.5), const Radius.circular(2)),
        Paint()
          ..shader = const LinearGradient(
            colors: [Colors.white, Colors.white70],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(Rect.fromLTWH(x, lineY, 20, 4.5)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================
// TOMBOL BOOSTER 3D
// ============================================================
class _Booster3DButton extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;

  const _Booster3DButton({
    required this.emoji,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 104,
        height: 58,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 6,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF013B6B),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black45,
                        blurRadius: 5,
                        offset: Offset(0, 4)),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: 7,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF4FC3F7),
                      Color(0xFF039BE5),
                      Color(0xFF0277BD),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.9), width: 2),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 10,
                      right: 10,
                      top: 4,
                      height: 11,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.35),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            emoji,
                            style: const TextStyle(
                              fontSize: 21,
                              shadows: [
                                Shadow(
                                    color: Colors.black54,
                                    offset: Offset(0, 2),
                                    blurRadius: 3),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 11.5,
                              shadows: [
                                Shadow(
                                    color: Colors.black54,
                                    offset: Offset(0, 1.5),
                                    blurRadius: 2),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
