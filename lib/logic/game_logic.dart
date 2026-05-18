import 'dart:math';
import '../models/game_tile.dart';

/// Core game logic for 2048
/// Handles all game mechanics: movement, merging, spawning tiles, etc.
class GameLogic {
  static const int gridSize = 4;
  static const int winCondition = 2048;
  static const int startTileValue = 2;

  /// Generates a random empty position in the grid
  static List<int>? getRandomEmptyPosition(List<List<GameTile>> grid) {
    final emptyPositions = <List<int>>[];

    for (var i = 0; i < gridSize; i++) {
      for (var j = 0; j < gridSize; j++) {
        if (grid[i][j].isEmpty) {
          emptyPositions.add([i, j]);
        }
      }
    }

    if (emptyPositions.isEmpty) return null;
    return emptyPositions[Random().nextInt(emptyPositions.length)];
  }

  /// Spawns a new tile (2 or 4) at a random empty position
  /// 90% chance for 2, 10% chance for 4
  static List<List<GameTile>>? spawnNewTile(List<List<GameTile>> grid) {
    final position = getRandomEmptyPosition(grid);
    if (position == null) return null;

    final newGrid = _copyGrid(grid);
    final value = Random().nextDouble() < 0.9 ? 2 : 4;
    final newTile = GameTile(
      value: value,
      id: '${position[0]}-${position[1]}-${DateTime.now().millisecondsSinceEpoch}',
    );

    newGrid[position[0]][position[1]] = newTile;
    return newGrid;
  }

  /// Moves tiles in the specified direction
  /// Returns a tuple of (newGrid, scoreGained, gridChanged)
  static (List<List<GameTile>>, int, bool) move(
    List<List<GameTile>> grid,
    MoveDirection direction,
  ) {
    var newGrid = _copyGrid(grid);
    var scoreGained = 0;
    var gridChanged = false;

    switch (direction) {
      case MoveDirection.up:
        (newGrid, scoreGained, gridChanged) = _moveUp(newGrid);
        break;
      case MoveDirection.down:
        (newGrid, scoreGained, gridChanged) = _moveDown(newGrid);
        break;
      case MoveDirection.left:
        (newGrid, scoreGained, gridChanged) = _moveLeft(newGrid);
        break;
      case MoveDirection.right:
        (newGrid, scoreGained, gridChanged) = _moveRight(newGrid);
        break;
    }

    return (newGrid, scoreGained, gridChanged);
  }

  /// Checks if the game is over (no valid moves left)
  static bool isGameOver(List<List<GameTile>> grid) {
    // Check if there are any empty cells
    for (var i = 0; i < gridSize; i++) {
      for (var j = 0; j < gridSize; j++) {
        if (grid[i][j].isEmpty) return false;
      }
    }

    // Check if any merge is possible
    for (var i = 0; i < gridSize; i++) {
      for (var j = 0; j < gridSize; j++) {
        final current = grid[i][j].value;
        // Check right neighbor
        if (j < gridSize - 1 && current == grid[i][j + 1].value) return false;
        // Check bottom neighbor
        if (i < gridSize - 1 && current == grid[i + 1][j].value) return false;
      }
    }

    return true;
  }

  /// Checks if the player has won (reached 2048)
  static bool hasWon(List<List<GameTile>> grid) {
    for (var i = 0; i < gridSize; i++) {
      for (var j = 0; j < gridSize; j++) {
        if (grid[i][j].value >= winCondition) return true;
      }
    }
    return false;
  }

  // ==================== PRIVATE HELPER METHODS ====================

  /// Creates a deep copy of the grid
  static List<List<GameTile>> _copyGrid(List<List<GameTile>> grid) =>
      List.generate(
        gridSize,
        (i) => List.generate(gridSize, (j) => grid[i][j]),
      );

  /// Moves tiles up and handles merging
  static (List<List<GameTile>>, int, bool) _moveUp(List<List<GameTile>> grid) {
    var scoreGained = 0;
    var gridChanged = false;

    for (var col = 0; col < gridSize; col++) {
      final (newColumn, columnScore, columnChanged) = _compressAndMerge([
        for (int row = 0; row < gridSize; row++) grid[row][col],
      ]);

      if (columnChanged) gridChanged = true;
      scoreGained += columnScore;

      for (var row = 0; row < gridSize; row++) {
        grid[row][col] = newColumn[row];
      }
    }

    return (grid, scoreGained, gridChanged);
  }

  /// Moves tiles down and handles merging
  static (List<List<GameTile>>, int, bool) _moveDown(
    List<List<GameTile>> grid,
  ) {
    var scoreGained = 0;
    var gridChanged = false;

    for (var col = 0; col < gridSize; col++) {
      var column = [for (int row = 0; row < gridSize; row++) grid[row][col]];
      column = column.reversed.toList();

      final (newColumn, columnScore, columnChanged) = _compressAndMerge(column);

      if (columnChanged) gridChanged = true;
      scoreGained += columnScore;

      newColumn.asMap().forEach((index, tile) {
        grid[gridSize - 1 - index][col] = tile;
      });
    }

    return (grid, scoreGained, gridChanged);
  }

  /// Moves tiles left and handles merging
  static (List<List<GameTile>>, int, bool) _moveLeft(
    List<List<GameTile>> grid,
  ) {
    var scoreGained = 0;
    var gridChanged = false;

    for (var row = 0; row < gridSize; row++) {
      final (newRow, rowScore, rowChanged) = _compressAndMerge(grid[row]);

      if (rowChanged) gridChanged = true;
      scoreGained += rowScore;

      grid[row] = newRow;
    }

    return (grid, scoreGained, gridChanged);
  }

  /// Moves tiles right and handles merging
  static (List<List<GameTile>>, int, bool) _moveRight(
    List<List<GameTile>> grid,
  ) {
    var scoreGained = 0;
    var gridChanged = false;

    for (var row = 0; row < gridSize; row++) {
      final line = grid[row].reversed.toList();

      final (newLine, lineScore, lineChanged) = _compressAndMerge(line);

      if (lineChanged) gridChanged = true;
      scoreGained += lineScore;

      grid[row] = newLine.reversed.toList();
    }

    return (grid, scoreGained, gridChanged);
  }

  /// Compresses tiles and merges equal adjacent tiles
  /// Returns (newLine, scoreGained, lineChanged)
  static (List<GameTile>, int, bool) _compressAndMerge(List<GameTile> line) {
    // Remove empty tiles
    final nonEmpty = line.where((tile) => tile.isNotEmpty).toList();

    // Merge adjacent equal tiles
    final merged = <GameTile>[];
    var scoreGained = 0;
    var lineChanged = false;

    var i = 0;
    while (i < nonEmpty.length) {
      if (i + 1 < nonEmpty.length &&
          nonEmpty[i].value == nonEmpty[i + 1].value) {
        // Merge two tiles
        final mergedValue = nonEmpty[i].value * 2;
        merged.add(
          GameTile(
            value: mergedValue,
            id: '${nonEmpty[i].id}-merged-${DateTime.now().millisecondsSinceEpoch}',
          ),
        );
        scoreGained += mergedValue;
        i += 2;
        lineChanged = true;
      } else {
        merged.add(nonEmpty[i]);
        i++;
      }
    }

    // Pad with empty tiles
    while (merged.length < gridSize) {
      merged.add(
        GameTile(
          value: 0,
          id: 'empty-${DateTime.now().millisecondsSinceEpoch}',
        ),
      );
    }

    // Check if line changed from original
    if (!lineChanged) {
      lineChanged = line != merged;
    }

    return (merged, scoreGained, lineChanged);
  }
}

/// Enum for movement directions
enum MoveDirection { up, down, left, right }
