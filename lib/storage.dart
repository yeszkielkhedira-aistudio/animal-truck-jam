import 'package:shared_preferences/shared_preferences.dart';

class Storage {
  static const _progressKey = 'completed_levels';

  static Future<Set<int>> getCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_progressKey) ?? []).map(int.parse).toSet();
  }

  static Future<void> markCompleted(int level) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_progressKey) ?? [];
    if (!list.contains(level.toString())) {
      list.add(level.toString());
      await prefs.setStringList(_progressKey, list);
    }
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_progressKey);
  }
}
