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

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late LevelDef level;
  late List<List<Animal>> pens;
  final List<Animal> waiting = [];

  int currentTruckIndex = 0;
  int currentLoad = 0;
  int moves = 0;
  bool _finished = false;
  int _lastExitedTruckId = -1;

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _initLevel();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _initLevel() {
    level = levels[widget.levelIndex];
    pens = level.pens.map((p) => List<Animal>.from(p)).toList();
    waiting.clear();
    currentTruckIndex = 0;
    currentLoad = 0;
    moves = 0;
    _finished = false;
    _lastExitedTruckId = -1;
    _autoBoardWaiting();
  }

  void _restart() {
    setState(() {
      _initLevel();
    });
  }

  TruckSpec? get currentTruck {
    if (currentTruckIndex >= level.trucks.length) return null;
    return level.trucks[currentTruckIndex];
  }

  void _autoBoardWaiting() {
    while (currentTruckIndex < level.trucks.length) {
      final truck = level.trucks[currentTruckIndex];
      if (currentLoad >= truck.capacity) {
        _lastExitedTruckId = currentTruckIndex;
        currentTruckIndex++;
        currentLoad = 0;
        continue;
      }
      final idx = waiting.indexOf(truck.animal);
      if (idx == -1) break;
      waiting.removeAt(idx);
      currentLoad++;
      if (currentLoad >= truck.capacity) {
        _lastExitedTruckId = currentTruckIndex;
        currentTruckIndex++;
        currentLoad = 0;
      }
    }
  }

  void _tapPen(int penIndex) {
    if (_finished) return;
    if (pens[penIndex].isEmpty) return;

    final animal = pens[penIndex].first;
    final truck = currentTruck;

    setState(() {
      if (truck != null && animal == truck.animal) {
        pens[penIndex].removeAt(0);
        currentLoad++;
        moves++;

        if (currentLoad >= truck.capacity) {
          _lastExitedTruckId = currentTruckIndex;
          currentTruckIndex++;
          currentLoad = 0;
          _autoBoardWaiting();
        }
      } else {
        if (waiting.length < level.waitingSlots) {
          pens[penIndex].removeAt(0);
          waiting.add(animal);
          moves++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Kandang tunggu penuh!'),
              duration: Duration(milliseconds: 700),
            ),
          );
        }
      }
    });

    _checkState();
  }

  void _tapWaiting(int index) {
    if (_finished) return;
    final truck = currentTruck;
    if (truck == null) return;
    if (waiting[index] == truck.animal) {
      setState(() {
        waiting.removeAt(index);
        currentLoad++;
        moves++;
        if (currentLoad >= truck.capacity) {
          _lastExitedTruckId = currentTruckIndex;
          currentTruckIndex++;
          currentLoad = 0;
          _autoBoardWaiting();
        }
      });
      _checkState();
    }
  }

  void _checkState() {
    final allPensEmpty = pens.every((p) => p.isEmpty);
    if (allPensEmpty &&
        waiting.isEmpty &&
        currentTruckIndex >= level.trucks.length) {
      _onWin();
      return;
    }

    final truck = currentTruck;
    if (truck != null && waiting.length >= level.waitingSlots) {
      final matchWaiting = waiting.contains(truck.animal);
      final matchFront = pens.any((p) => p.isNotEmpty && p.first == truck.animal);
      if (!matchWaiting && !matchFront) {
        _onStuck();
      }
    }
  }

  Future<void> _onWin() async {
    if (_finished) return;
    _finished = true;
    await Storage.markCompleted(widget.levelIndex + 1);
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🎉 Semua Hewan Terangkut!'),
        content: Text('Level selesai dalam $moves langkah.'),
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
    if (_finished) return;
    _finished = true;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🚦 Macet Buntu!'),
        content: const Text(
            'Kandang tunggu penuh dan tidak ada hewan yang cocok dengan truk terdepan.'),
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
      body: Stack(
        children: [
          // Background jalan aspal + rumput ala Bus Go!
          Positioned.fill(
            child: CustomPaint(painter: _RoadBackgroundPainter()),
          ),
          SafeArea(
            child: Column(
              children: [
                _topHud(),
                _activeTruckDock(),
                _trafficJamQueue(),
                _waitingPlatform(),
                Expanded(child: _animalPens()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topHud() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        children: [
          _roundBtn(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF1E232C).withOpacity(0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              'LEVEL ${widget.levelIndex + 1}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 15,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF1E232C).withOpacity(0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              'Langkah: $moves',
              style: const TextStyle(
                color: Colors.amberAccent,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _roundBtn(
            icon: Icons.refresh_rounded,
            onTap: _restart,
          ),
        ],
      ),
    );
  }

  Widget _roundBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFF232833),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white30, width: 1.5),
          boxShadow: const [
            BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 19),
      ),
    );
  }

  // Area bongkar muat truk terdepan (2.5D bay di jalan aspal)
  Widget _activeTruckDock() {
    final truck = currentTruck;
    if (truck == null) {
      return const SizedBox(height: 136);
    }
    return Container(
      height: 140,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        transitionBuilder: (child, anim) {
          final offsetAnim = Tween<Offset>(
            begin: const Offset(0.8, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutBack));
          return SlideTransition(
            position: offsetAnim,
            child: FadeTransition(opacity: anim, child: child),
          );
        },
        child: Container(
          key: ValueKey('dock_$currentTruckIndex'),
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2B313C), Color(0xFF1F242D)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.amber.withOpacity(0.7), width: 2),
            boxShadow: const [
              BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: truck.animal.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${truck.sizeLabel} • Muat ${truck.capacity} ${truck.animal.emoji}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$currentLoad / ${truck.capacity}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Center(
                  child: CartoonTruckWidget(
                    animal: truck.animal,
                    capacity: truck.capacity,
                    filled: currentLoad,
                    large: true,
                    departing: _lastExitedTruckId == currentTruckIndex - 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Antrian truk macet (kecil sampai trailer besar)
  Widget _trafficJamQueue() {
    return Container(
      height: 86,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: level.trucks.length,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        itemBuilder: (context, i) {
          final t = level.trucks[i];
          if (i < currentTruckIndex) {
            return Container(
              width: 56,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: const Center(
                child: Text('✅', style: TextStyle(fontSize: 20)),
              ),
            );
          }
          final isFront = i == currentTruckIndex;
          if (isFront) {
            return Container(
              width: 10,
              margin: const EdgeInsets.only(right: 4),
              alignment: Alignment.center,
              child: const Icon(Icons.arrow_forward_rounded,
                  color: Colors.amber, size: 18),
            );
          }
          final width = 74.0 + (t.capacity - 3) * 12.0;
          return Container(
            width: width,
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF343A46).withOpacity(0.92),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.animal.primary.withOpacity(0.7), width: 1.5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: CartoonTruckWidget(
                    animal: t.animal,
                    capacity: t.capacity,
                    filled: 0,
                    large: false,
                  ),
                ),
                Text(
                  '${t.capacity} ${t.animal.emoji}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Platform / kandang tunggu di trotoar
  Widget _waitingPlatform() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFD7DCE2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'KANDANG TUNGGU',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF37474F),
                ),
              ),
              Text(
                '${waiting.length}/${level.waitingSlots} slot',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD84315),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(level.waitingSlots, (i) {
                final has = i < waiting.length;
                final a = has ? waiting[i] : null;
                final isMatch = has && currentTruck != null && a == currentTruck!.animal;
                return GestureDetector(
                  onTap: has ? () => _tapWaiting(i) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: has ? a!.primary : const Color(0xFFB0BEC5),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isMatch ? Colors.amber : Colors.white,
                        width: isMatch ? 3 : 2,
                      ),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Center(
                      child: has
                          ? Text(a!.emoji, style: const TextStyle(fontSize: 20))
                          : const Icon(Icons.circle_outlined,
                              size: 16, color: Colors.white54),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // Kandang-kandang hewan di bagian bawah
  Widget _animalPens() {
    final truck = currentTruck;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Row(
        children: List.generate(pens.length, (penIndex) {
          final pen = pens[penIndex];
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6DB85B), Color(0xFF478B37)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF8D6E63), width: 3),
                boxShadow: const [
                  BoxShadow(color: Colors.black38, blurRadius: 5, offset: Offset(0, 3)),
                ],
              ),
              child: Column(
                children: [
                  // Atap/pagar kayu atas
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    decoration: const BoxDecoration(
                      color: Color(0xFF795548),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                    ),
                    child: Text(
                      'Kandang ${penIndex + 1}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                      itemCount: pen.length,
                      itemBuilder: (context, idx) {
                        final animal = pen[idx];
                        final isFront = idx == 0;
                        final isMatch =
                            isFront && truck != null && animal == truck.animal;
                        return GestureDetector(
                          onTap: isFront ? () => _tapPen(penIndex) : null,
                          child: AnimatedScale(
                            scale: isMatch ? 1.04 : (isFront ? 1.0 : 0.88),
                            duration: const Duration(milliseconds: 200),
                            child: Container(
                              height: 48,
                              margin: const EdgeInsets.symmetric(vertical: 3),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    animal.primary.withOpacity(isFront ? 1.0 : 0.65),
                                    animal.dark.withOpacity(isFront ? 0.95 : 0.55),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isMatch
                                      ? Colors.amberAccent
                                      : (isFront ? Colors.white : Colors.black26),
                                  width: isMatch ? 3 : 1.5,
                                ),
                                boxShadow: isFront
                                    ? const [
                                        BoxShadow(
                                            color: Colors.black38,
                                            blurRadius: 4,
                                            offset: Offset(0, 2))
                                      ]
                                    : null,
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    animal.emoji,
                                    style: TextStyle(fontSize: isFront ? 26 : 19),
                                  ),
                                  if (isFront)
                                    Positioned(
                                      top: 2,
                                      right: 4,
                                      child: Icon(
                                        Icons.keyboard_arrow_up_rounded,
                                        color: isMatch
                                            ? Colors.amberAccent
                                            : Colors.white70,
                                        size: 16,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ============================================================
// GRAFIS TRUK KARTUN 2.5D (kabin, kaca, roda, bak kargo 3-7)
// ============================================================
class CartoonTruckWidget extends StatelessWidget {
  final Animal animal;
  final int capacity;
  final int filled;
  final bool large;
  final bool departing;

  const CartoonTruckWidget({
    super.key,
    required this.animal,
    required this.capacity,
    required this.filled,
    this.large = false,
    this.departing = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TruckPainter(
        animal: animal,
        capacity: capacity,
        filled: filled,
        large: large,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _TruckPainter extends CustomPainter {
  final Animal animal;
  final int capacity;
  final int filled;
  final bool large;

  _TruckPainter({
    required this.animal,
    required this.capacity,
    required this.filled,
    required this.large,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = size.width;
    final wheelR = h * 0.14;
    final bodyBottom = h - wheelR * 0.85;
    final bodyTop = h * 0.10;
    final bodyH = bodyBottom - bodyTop;

    // Bayangan chassis
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.38)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, bodyBottom - 2, w * 0.92, wheelR * 1.2),
        const Radius.circular(8),
      ),
      shadowPaint,
    );

    // Proporsi panjang bak berdasarkan kapasitas (3-7)
    final cabW = capacity >= 6 ? w * 0.22 : w * 0.28;
    final cargoW = w - cabW - w * 0.04;
    final cargoLeft = w * 0.02;
    final cabLeft = cargoLeft + cargoW - 2;

    // --- BAK KARGO ---
    final cargoRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cargoLeft, bodyTop, cargoW, bodyH * 0.82),
      const Radius.circular(8),
    );

    // Gradasi warna bodi kargo
    final cargoPaint = Paint()
      ..shader = LinearGradient(
        colors: [animal.primary, animal.dark],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(cargoRect.outerRect);
    canvas.drawRRect(cargoRect, cargoPaint);

    // List putih / atap kargo
    final roofH = bodyH * 0.16;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cargoLeft + 2, bodyTop + 2, cargoW - 4, roofH),
        const Radius.circular(5),
      ),
      Paint()..color = Colors.white.withOpacity(0.85),
    );

    // Garis tepi kargo
    canvas.drawRRect(
      cargoRect,
      Paint()
        ..color = animal.dark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Jendela/seat hewan di sepanjang bak (3 sampai 7)
    final seats = capacity;
    final slotPad = cargoW * 0.06;
    final slotAreaW = cargoW - slotPad * 2;
    final slotW = slotAreaW / seats;
    final slotTop = bodyTop + roofH + 4;
    final slotH = bodyH * 0.52;

    for (int i = 0; i < seats; i++) {
      final sx = cargoLeft + slotPad + i * slotW + 1;
      final sw = slotW - 2;
      final isFilled = i < filled;
      final slotRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(sx, slotTop, sw, slotH),
        const Radius.circular(4),
      );
      canvas.drawRRect(
        slotRect,
        Paint()
          ..color = isFilled
              ? Colors.white.withOpacity(0.95)
              : Colors.black.withOpacity(0.28),
      );
      canvas.drawRRect(
        slotRect,
        Paint()
          ..color = Colors.white.withOpacity(0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );

      // Emoji hewan di dalam slot
      final tp = TextPainter(
        text: TextSpan(
          text: isFilled ? animal.emoji : '·',
          style: TextStyle(
            fontSize: large ? (sw * 0.62).clamp(9.0, 18.0) : (sw * 0.8).clamp(7.0, 13.0),
            color: Colors.black54,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(sx + (sw - tp.width) / 2, slotTop + (slotH - tp.height) / 2),
      );
    }

    // --- KABIN DEPAN ---
    final cabRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cabLeft, bodyTop + bodyH * 0.06, cabW + 2, bodyH * 0.78),
      const Radius.circular(7),
    );
    canvas.drawRRect(
      cabRect,
      Paint()..color = animal.primary.withOpacity(0.92),
    );
    canvas.drawRRect(
      cabRect,
      Paint()
        ..color = animal.dark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Kaca depan & jendela samping
    final glassPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFB3E5FC), Color(0xFF4FC3F7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(cabRect.outerRect);

    final winRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        cabLeft + cabW * 0.18,
        bodyTop + bodyH * 0.14,
        cabW * 0.72,
        bodyH * 0.36,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(winRect, glassPaint);
    canvas.drawRRect(
      winRect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Lampu depan kuning
    canvas.drawCircle(
      Offset(cabLeft + cabW * 0.88, bodyBottom - bodyH * 0.16),
      bodyH * 0.065,
      Paint()..color = Colors.yellowAccent,
    );

    // --- RODA ---
    void drawWheel(double cx) {
      final cy = bodyBottom + wheelR * 0.15;
      canvas.drawCircle(Offset(cx, cy), wheelR, Paint()..color = const Color(0xFF212121));
      canvas.drawCircle(
        Offset(cx, cy),
        wheelR * 0.48,
        Paint()..color = const Color(0xFFB0BEC5),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        wheelR * 0.2,
        Paint()..color = const Color(0xFF455A64),
      );
    }

    // Roda depan
    drawWheel(cabLeft + cabW * 0.45);
    // Roda belakang (trailer panjang dapat 2 sumbu)
    drawWheel(cargoLeft + cargoW * 0.22);
    if (capacity >= 5) {
      drawWheel(cargoLeft + cargoW * 0.62);
    } else {
      drawWheel(cargoLeft + cargoW * 0.12);
    }
  }

  @override
  bool shouldRepaint(covariant _TruckPainter old) =>
      old.animal != animal ||
      old.capacity != capacity ||
      old.filled != filled ||
      old.large != large;
}

// ============================================================
// BACKGROUND JALAN ASPAL + MARKA + RUMPUT
// ============================================================
class _RoadBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Aspal utama
    final asphalt = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF424854), Color(0xFF2F343E), Color(0xFF3B414D)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Offset.zero & size, asphalt);

    // Marka putus-putus kuning jalan
    final dashPaint = Paint()
      ..color = Colors.amber.withOpacity(0.45)
      ..strokeWidth = 3;
    final yLine = size.height * 0.34;
    for (double x = 0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, yLine), Offset(x + 18, yLine), dashPaint);
    }

    // Trotoar / pembatas jalan
    final curbY = size.height * 0.45;
    canvas.drawRect(
      Rect.fromLTWH(0, curbY, size.width, 8),
      Paint()..color = const Color(0xFF90A4AE),
    );

    // Rumput area kandang bawah
    canvas.drawRect(
      Rect.fromLTWH(0, curbY + 8, size.width, size.height - curbY - 8),
      Paint()..color = const Color(0xFF33691E),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
