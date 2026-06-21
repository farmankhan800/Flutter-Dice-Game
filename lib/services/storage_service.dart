import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_model.dart';

class StorageService {
  static const String _historyKey = 'game_history';
  static const String _statsKey = 'player_stats';
  static const String _settingsKey = 'game_settings';

  // Save game result to history
  static Future<void> saveGameResult(GameResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getGameHistory();
    history.insert(0, result);
    // Keep only last 50 games
    if (history.length > 50) history.removeLast();
    final jsonList = history.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList(_historyKey, jsonList);
  }

  // Get all game history
  static Future<List<GameResult>> getGameHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_historyKey) ?? [];
    return jsonList.map((s) => GameResult.fromJson(jsonDecode(s))).toList();
  }

  // Save player stats
  static Future<void> savePlayerStats(Map<String, PlayerStats> statsMap) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonMap = statsMap.map((k, v) => MapEntry(k, jsonEncode(v.toJson())));
    await prefs.setString(_statsKey, jsonEncode(jsonMap));
  }

  // Get player stats
  static Future<Map<String, PlayerStats>> getPlayerStats() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_statsKey);
    if (jsonStr == null) return {};
    final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
    return jsonMap.map(
      (k, v) => MapEntry(k, PlayerStats.fromJson(jsonDecode(v))),
    );
  }

  // Save settings
  static Future<void> saveSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings));
  }

  // Get settings
  static Future<Map<String, dynamic>> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_settingsKey);
    if (jsonStr == null) {
      return {
        'soundEnabled': true,
        'vibrationEnabled': true,
        'maxRounds': 5,
        'player1Name': 'Player 1',
        'player2Name': 'Player 2',
        'animationSpeed': 'Normal',
      };
    }
    return jsonDecode(jsonStr);
  }

  // Clear all data
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
