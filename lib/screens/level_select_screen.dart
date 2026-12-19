import 'package:flutter/material.dart';
import '../levels.dart';
import '../storage.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  Set<int> completed = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = await Storage.getCompleted();
    if (mounted) setState(() => completed = c);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Level')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1,
        ),
        itemCount: levels.length,
        itemBuilder: (context, index) {
          final num = index + 1;
          final isCompleted = completed.contains(num);
          final isUnlocked =
              index == 0 || completed.contains(num - 1) || isCompleted;
          return _tile(num, isUnlocked, isCompleted, index);
        },
      ),
    );
  }

  Widget _tile(int num, bool unlocked, bool completed, int idx) {
    return GestureDetector(
      onTap: unlocked ? () => _open(idx) : null,
      child: Container(
        decoration: BoxDecoration(
          color: completed
              ? const Color(0xFF4CAF50)
              : unlocked
                  ? Colors.white
                  : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: completed ? Colors.green.shade700 : Colors.grey.shade400,
            width: 2,
          ),
        ),
        child: Center(
          child: unlocked
              ? Text(
                  completed ? '✓' : '$num',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: completed ? Colors.white : Colors.grey.shade800,
                  ),
                )
              : const Icon(Icons.lock, color: Colors.grey),
        ),
      ),
    );
  }

  Future<void> _open(int idx) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GameScreen(levelIndex: idx)),
    );
    _load();
  }
}
