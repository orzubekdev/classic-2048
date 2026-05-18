import 'package:classic_2048/logic/game_logic.dart';
import 'package:classic_2048/models/game_tile.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

/// Provider for managing all game state and logic
/// Handles score, best score persistence, game moves, and game reset
class GameProvider extends ChangeNotifier {
  static const String _bestScoreKey = 'best_score_2048';

  late GameState gameState;
  late SharedPreferences _prefs;
  late int _bestScore;

  /// Initialize the game provider
  /// Must be called before using the provider
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _bestScore = _prefs.getInt(_bestScoreKey) ?? 0;
    _startNewGame();
  }

  /// Current best score
  int get bestScore => _bestScore;

  /// Is dark mode enabled
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  /// Toggle dark mode
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  /// Handles swipe/directional movement
  /// Returns true if the move was valid, false otherwise
  Future<bool> move(MoveDirection direction) async {
    if (gameState.isGameOver || gameState.hasWon) {
      return false;
    }

    // Perform the move
    final (newGrid, scoreGained, gridChanged) = GameLogic.move(
      gameState.grid,
      direction,
    );

    if (!gridChanged) {
      return false; // Invalid move
    }

    // Save current state to history for undo
    _addToHistory();

    // Update grid and score
    gameState = gameState.copyWith(
      grid: newGrid,
      score: gameState.score + scoreGained,
    );

    // Trigger haptic feedback
    await _triggerHaptic();

    // Spawn new tile
    final gridWithNewTile = GameLogic.spawnNewTile(newGrid);
    if (gridWithNewTile != null) {
      gameState = gameState.copyWith(grid: gridWithNewTile);
    }

    // Check win condition
    if (!gameState.hasWon && GameLogic.hasWon(gameState.grid)) {
      gameState = gameState.copyWith(hasWon: true);
    }

    // Check game over condition
    if (GameLogic.isGameOver(gameState.grid)) {
      gameState = gameState.copyWith(isGameOver: true);
      await _updateBestScore();
    }

    notifyListeners();
    return true;
  }

  /// Starts a new game
  void newGame() {
    _startNewGame();
    notifyListeners();
  }

  /// Undoes the last move (if available)
  bool undo() {
    if (gameState.history.isEmpty) return false;

    final lastSnapshot = gameState.history.removeLast();

    // Reconstruct grid from values
    final grid = List.generate(
      4,
      (i) => List.generate(
        4,
        (j) => GameTile(
          value: lastSnapshot.gridValues[i][j],
          id: '$i-$j-${lastSnapshot.gridValues[i][j]}',
        ),
      ),
    );

    gameState = gameState.copyWith(
      grid: grid,
      score: lastSnapshot.score,
      isGameOver: false,
      hasWon: false,
      history: gameState.history,
    );

    notifyListeners();
    return true;
  }

  /// Continue playing after reaching 2048
  void continueAfterWin() {
    gameState = gameState.copyWith(hasWon: false);
    notifyListeners();
  }

  // ==================== PRIVATE METHODS ====================

  /// Initializes a brand new game
  void _startNewGame() {
    gameState = GameState.initial(_bestScore);
    // Spawn two initial tiles
    var grid = gameState.grid;
    grid = GameLogic.spawnNewTile(grid) ?? grid;
    grid = GameLogic.spawnNewTile(grid) ?? grid;
    gameState = gameState.copyWith(grid: grid);
  }

  /// Adds current game state to history for undo
  void _addToHistory() {
    final gridValues = List.generate(
      4,
      (i) => List.generate(4, (j) => gameState.grid[i][j].value),
    );

    final snapshot = GameSnapshot(
      gridValues: gridValues,
      score: gameState.score,
    );

    gameState.history.add(snapshot);

    // Limit history to last 20 moves to save memory
    if (gameState.history.length > 20) {
      gameState.history.removeAt(0);
    }
  }

  /// Updates best score if current score is higher
  Future<void> _updateBestScore() async {
    if (gameState.score > _bestScore) {
      _bestScore = gameState.score;
      await _prefs.setInt(_bestScoreKey, _bestScore);
      gameState = gameState.copyWith(bestScore: _bestScore);
    }
  }

  /// Triggers haptic feedback on valid move
  Future<void> _triggerHaptic() async {
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        await Vibration.vibrate(duration: 15);
      }
    } catch (e) {
      // Vibration not supported on this device
    }
  }
}
