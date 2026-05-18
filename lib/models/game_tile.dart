/// Represents a single tile in the 2048 game grid
class GameTile {
  GameTile({required this.value, required this.id});

  /// The current value of the tile (2, 4, 8, 16, etc.)
  /// A value of 0 means the tile is empty
  final int value;

  /// Unique identifier for animation purposes
  final String id;

  /// Creates a copy of the tile with optional value override
  GameTile copyWith({int? value, String? id}) =>
      GameTile(value: value ?? this.value, id: id ?? this.id);

  /// Checks if the tile is empty (value == 0)
  bool get isEmpty => value == 0;

  /// Checks if the tile is empty (value == 0)
  bool get isNotEmpty => value != 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameTile &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;
}

/// Represents the state of the entire game
class GameState {
  GameState({
    required this.grid,
    required this.score,
    required this.bestScore,
    required this.isGameOver,
    required this.hasWon,
    required this.history,
    required this.tilePositions,
  });

  /// Creates an initial game state (new game)
  factory GameState.initial(int bestScore) {
    final grid = List.generate(
      4,
      (i) => List.generate(4, (j) => GameTile(value: 0, id: '$i-$j-0')),
    );
    return GameState(
      grid: grid,
      score: 0,
      bestScore: bestScore,
      isGameOver: false,
      hasWon: false,
      history: [],
      tilePositions: {},
    );
  }

  /// 4x4 grid of tiles
  final List<List<GameTile>> grid;

  /// Current score in the game
  final int score;

  /// Best score ever achieved
  final int bestScore;

  /// Whether the game is over
  final bool isGameOver;

  /// Whether the player has won (reached 2048)
  final bool hasWon;

  /// History of game states for undo functionality
  final List<GameSnapshot> history;

  /// Stores previous position for animation reference
  final Map<String, Offset> tilePositions;

  /// Creates a copy of the game state with optional overrides
  GameState copyWith({
    List<List<GameTile>>? grid,
    int? score,
    int? bestScore,
    bool? isGameOver,
    bool? hasWon,
    List<GameSnapshot>? history,
    Map<String, Offset>? tilePositions,
  }) => GameState(
    grid: grid ?? this.grid,
    score: score ?? this.score,
    bestScore: bestScore ?? this.bestScore,
    isGameOver: isGameOver ?? this.isGameOver,
    hasWon: hasWon ?? this.hasWon,
    history: history ?? this.history,
    tilePositions: tilePositions ?? this.tilePositions,
  );
}

/// Represents a snapshot of game state for undo functionality
class GameSnapshot {
  GameSnapshot({required this.gridValues, required this.score});
  final List<List<int>> gridValues;
  final int score;
}

/// Represents a 2D offset for tile positioning
class Offset {
  Offset(this.row, this.col);
  final int row;
  final int col;
}
