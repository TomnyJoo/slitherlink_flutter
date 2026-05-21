import 'dart:async';
import 'package:flutter/material.dart';
import '../model/puzzle_generator.dart';
import '../model/edge_position.dart';
import '../model/difficulty.dart';
import '../model/game_model.dart';
import '../services/storage_service.dart';
import 'audio_viewmodel.dart';
import 'settings_viewmodel.dart';

/// 游戏视图模型,负责管理游戏状态和用户交互
class GameViewModel extends ChangeNotifier {
  // region 数据模型
  final generator = PuzzleGenerator();
  final StorageService _storage;

  late List<GameBoard> _boards;
  late GameBoard _gameBoard;
  late GameBoard _answerBoard;
  Difficulty _difficulty = Difficulty.medium;
  int _elapsedTime = 0;
  int _moves = 0;
  Timer? _timer;
  bool _isCompleted = false;
  final List<GameBoard> _history = [];
  int _historyIndex = -1;
  bool _isShowingSolution = false;

  late AudioViewModel audioViewModel;
  late SettingsViewModel _settings;
  // endregion

  // region 公共访问器
  GameBoard get gameBoard => _gameBoard;
  Difficulty get difficulty => _difficulty;
  int get elapsedTime => _elapsedTime;
  int get moves => _moves;
  bool get isCompleted => _isCompleted;
  bool get isShowingSolution => _isShowingSolution;
  bool get canUndo => _historyIndex > 0;
  bool get canRedo => _historyIndex < _history.length - 1;
  // endregion

  // region 构造函数
  GameViewModel({
    required this.audioViewModel,
    required SettingsViewModel settings,
    StorageService? storage,
  })  : _storage = storage ?? StorageService(statsKey: settings.statsKey) {
    _settings = settings;
    _gameBoard = GameBoard(5);
  }
  // endregion

  // region 游戏控制
  void setDifficulty(Difficulty difficulty) {
    _difficulty = difficulty;
    notifyListeners();
  }

  void startNewGame() async {
    _timer?.cancel();
    await _storage.clearSavedGame();

    try {
      _boards = generator.generatePuzzle(difficulty);
      if (_boards.length < 2) {
        throw StateError('生成器必须返回至少两个棋盘');
      }
      _answerBoard = _boards[0];
      _gameBoard = _boards[1].copy();

      _moves = 0;
      _elapsedTime = 0;
      _history.clear();
      _historyIndex = -1;
      _isCompleted = false;
      _isShowingSolution = false;

      _startTimer();

      await Future.delayed(const Duration(milliseconds: 100));
      await audioViewModel.playSoundEffect('music/start_sound.mp3');

      _saveToHistory();
      notifyListeners();
    } catch (e) {
      debugPrint('生成新游戏失败: $e');
      startNewGame();
    }
  }

  Future<bool> checkSavedGame() => _storage.hasSavedGame();

  void _startTimer() {
    _timer?.cancel();
    _elapsedTime = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _elapsedTime++;
      if (_settings.autoSaveEnabled && _elapsedTime % 10 == 0) {
        saveGame();
      }
      notifyListeners();
    });
    audioViewModel.handleGameStateChanged(true);
  }

  void stopTimer() {
    _timer?.cancel();
    _timer = null;
    audioViewModel.handleGameStateChanged(false);
  }

  void toggleEdge(int row, int col, EdgePosition position) {
    if (_isCompleted || _isShowingSolution) return;
    _gameBoard.toggleEdge(row, col, position);
    _moves++;
    _isCompleted = _gameBoard.isCompleted();
    if (_isCompleted) {
      stopTimer();
    }
    _saveToHistory();
    notifyListeners();
  }

  void undo() {
    if (canUndo) {
      _historyIndex--;
      _gameBoard = _history[_historyIndex].copy();
      notifyListeners();
    }
  }

  void redo() {
    if (canRedo) {
      _historyIndex++;
      _gameBoard = _history[_historyIndex].copy();
      notifyListeners();
    }
  }

  void reset() {
    _timer?.cancel();
    _gameBoard = _boards[1].copy();
    _moves = 0;
    _elapsedTime = 0;
    _isCompleted = false;
    _history.clear();
    _historyIndex = -1;
    _saveToHistory();
    _startTimer();
    notifyListeners();
  }

  void showSolution() {
    if (!_isShowingSolution) {
      _history.add(_gameBoard.copy());
      _gameBoard = _answerBoard.copy();
      _isShowingSolution = true;
    } else {
      _gameBoard = _history.last.copy();
      _history.removeLast();
      _isShowingSolution = false;
    }
    notifyListeners();
  }

  // endregion

  // region 游戏状态保存和加载
  void _saveToHistory() {
    if (_historyIndex < _history.length - 1) {
      _history.removeRange(_historyIndex + 1, _history.length);
    }

    _history.add(_gameBoard.copy());
    _historyIndex = _history.length - 1;
  }

  Future<void> saveGame() async {
    await _storage.saveGameState(
      difficultyIndex: _difficulty.index,
      elapsedTime: _elapsedTime,
      moves: _moves,
      history: _history,
      historyIndex: _historyIndex,
      currentBoard: _gameBoard,
    );
  }

  Future<Map<String, int>> loadStatistics() => _storage.loadStatistics();


  Future<void> loadGame() async {
    final state = await _storage.loadGameState();

    if (state == null) {
      _boards = generator.generatePuzzle(_difficulty);
      _answerBoard = _boards[0];
      _gameBoard = _boards[1].copy();
      _moves = 0;
      _elapsedTime = 0;
      _history.clear();
      _historyIndex = -1;
      _isCompleted = false;
      _isShowingSolution = false;
      _startTimer();
      notifyListeners();
      return;
    }

    _difficulty = Difficulty.values[state.difficultyIndex];
    _elapsedTime = state.elapsedTime;
    _moves = state.moves;
    _history.clear();
    if (state.history != null) _history.addAll(state.history!);
    _historyIndex = state.historyIndex;
    if (state.board != null) _gameBoard = state.board!;
    _isCompleted = false;
    _isShowingSolution = false;
    _startTimer();
    notifyListeners();
  }

  Future<void> updateStatistics() async {
    if (_isCompleted) {
      await _storage.updateStatistics(_difficulty.displayName);
    }
  }
  // endregion

  void updateSettings(SettingsViewModel newSettings) {
    _settings = newSettings;
    if (newSettings.autoSaveEnabled) {
      saveGame();
    }
  }
}
