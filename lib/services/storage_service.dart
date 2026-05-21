import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/game_model.dart';

class StorageService {
  final String statsKey;
  
  static const String _gameStateKey = 'slitherlink_game_state';
  static const String _difficultyKey = 'slitherlink_difficulty';
  static const String _elapsedTimeKey = 'slitherlink_elapsed_time';
  static const String _movesKey = 'slitherlink_moves';
  static const String _historyKey = 'slitherlink_history';
  static const String _historyIndexKey = 'slitherlink_history_index';

  StorageService({required this.statsKey});

  Future<bool> hasSavedGame() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_gameStateKey);
  }

  Future<void> clearSavedGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_gameStateKey);
    await prefs.remove(_difficultyKey);
    await prefs.remove(_elapsedTimeKey);
    await prefs.remove(_movesKey);
    await prefs.remove(_historyKey);
    await prefs.remove(_historyIndexKey);
  }

  Future<void> saveGameState({
    required int difficultyIndex,
    required int elapsedTime,
    required int moves,
    required List<GameBoard> history,
    required int historyIndex,
    required GameBoard currentBoard,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_difficultyKey, difficultyIndex);
    await prefs.setInt(_elapsedTimeKey, elapsedTime);
    await prefs.setInt(_movesKey, moves);

    final historyJson = history.map(_serializeBoard).toList();
    await prefs.setStringList(_historyKey, historyJson);
    await prefs.setInt(_historyIndexKey, historyIndex);

    await prefs.setString(_gameStateKey, _serializeBoard(currentBoard));
  }

  Future<GameStateData?> loadGameState() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_gameStateKey)) return null;

    final difficultyIndex = prefs.getInt(_difficultyKey);
    final elapsedTime = prefs.getInt(_elapsedTimeKey) ?? 0;
    final moves = prefs.getInt(_movesKey) ?? 0;
    final historyJson = prefs.getStringList(_historyKey);
    final historyIndex = prefs.getInt(_historyIndexKey) ?? 0;
    final gameState = prefs.getString(_gameStateKey);

    List<GameBoard>? history;
    if (historyJson != null) {
      history = historyJson.map(_deserializeBoard).toList();
    }

    return GameStateData(
      difficultyIndex: difficultyIndex ?? 0,
      elapsedTime: elapsedTime,
      moves: moves,
      history: history,
      historyIndex: historyIndex,
      board: gameState != null ? _deserializeBoard(gameState) : null,
    );
  }

  Future<Map<String, int>> loadStatistics() async {
    final prefs = await SharedPreferences.getInstance();
    final statsJson = prefs.getString(statsKey);
    if (statsJson == null) return {};
    try {
      final decoded = jsonDecode(statsJson) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value as int));
    } catch (e) {
      return {};
    }
  }

  Future<void> updateStatistics(String difficultyName) async {
    final prefs = await SharedPreferences.getInstance();
    final statsJson = prefs.getString(statsKey);
    Map<String, int> stats = {};
    if (statsJson != null) {
      try {
        final decoded = jsonDecode(statsJson) as Map<String, dynamic>;
        stats = decoded.map((key, value) => MapEntry(key, value as int));
      } catch (e) {
        // 使用默认空 stats
      }
    }
    stats[difficultyName] = (stats[difficultyName] ?? 0) + 1;
    await prefs.setString(statsKey, jsonEncode(stats));
  }

  String _serializeBoard(GameBoard board) {
    final data = {
      'size': board.size,
      'cells': board.cells.map((row) => row.map((cell) => {
        'clue': cell.clue,
        'topEdge': cell.topEdge,
        'rightEdge': cell.rightEdge,
        'bottomEdge': cell.bottomEdge,
        'leftEdge': cell.leftEdge,
      }).toList()).toList(),
    };
    return jsonEncode(data);
  }

  GameBoard _deserializeBoard(String jsonString) {
    final data = jsonDecode(jsonString);
    final size = data['size'] as int;
    final board = GameBoard(size);
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        final cellData = data['cells'][row][col];
        final cell = board.getCell(row, col);
        cell.clue = cellData['clue'];
        cell.topEdge = cellData['topEdge'] ?? false;
        cell.rightEdge = cellData['rightEdge'] ?? false;
        cell.bottomEdge = cellData['bottomEdge'] ?? false;
        cell.leftEdge = cellData['leftEdge'] ?? false;
      }
    }
    return board;
  }
}

class GameStateData {
  final int difficultyIndex;
  final int elapsedTime;
  final int moves;
  final List<GameBoard>? history;
  final int historyIndex;
  final GameBoard? board;

  GameStateData({
    required this.difficultyIndex,
    required this.elapsedTime,
    required this.moves,
    required this.history,
    required this.historyIndex,
    required this.board,
  });
}
