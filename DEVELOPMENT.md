# Development Guide

This document explains the architecture, design decisions, and coding patterns used in the 2048 game.

## Architecture Overview

The project follows a **Clean Architecture** approach with clear separation of concerns:

```
┌─────────────────────────────────────────────────────────┐
│                    UI Layer (screens/)                  │
│  - GameScreen: Main game interface and user interaction │
└──────────────┬──────────────────────────────────────────┘
               │
┌──────────────▼──────────────────────────────────────────┐
│               Widget Layer (widgets/)                    │
│  - GameGrid: Grid display                               │
│  - AnimatedGameTile: Tile rendering with animations     │
│  - TileColors: Theme and color management               │
└──────────────┬──────────────────────────────────────────┘
               │
┌──────────────▼──────────────────────────────────────────┐
│            State Management (providers/)                │
│  - GameProvider: Centralized state management           │
│    * Coordinates between logic and UI                   │
│    * Persists data with SharedPreferences              │
│    * Triggers haptic feedback                           │
└──────────────┬──────────────────────────────────────────┘
               │
┌──────────────▼──────────────────────────────────────────┐
│              Logic Layer (logic/)                        │
│  - GameLogic: Pure game mechanics                       │
│    * Movement calculations                              │
│    * Tile merging algorithm                             │
│    * Game state validation                              │
└──────────────┬──────────────────────────────────────────┘
               │
┌──────────────▼──────────────────────────────────────────┐
│              Data Layer (models/)                        │
│  - GameTile: Tile representation                        │
│  - GameState: Complete game state                       │
│  - GameSnapshot: Historical snapshots for undo          │
└─────────────────────────────────────────────────────────┘
```

## Design Patterns Used

### 1. Provider Pattern (State Management)

**File**: `lib/providers/game_provider.dart`

The Provider pattern creates a single source of truth for game state:

```dart
// Usage in widgets
Consumer<GameProvider>(
  builder: (context, gameProvider, _) {
    return GameGrid(grid: gameProvider.gameState.grid);
  },
)
```

**Benefits**:
- Centralized state management
- Reactive UI updates
- Easy to test (inject mock providers)
- Efficient rebuilds with Consumer

### 2. Separation of Logic from UI

**Pure Logic** (`game_logic.dart`):
- No Flutter dependencies
- Testable without widgets
- Reusable across platforms

**Example**:
```dart
// Pure function, no side effects
(newGrid, scoreGained, changed) = GameLogic.move(grid, direction);
```

### 3. Immutable Data Models

**File**: `lib/models/game_tile.dart`

Data classes use immutability for predictability:

```dart
class GameTile {
  final int value;
  final String id;
  
  // Copy constructor for modifications
  GameTile copyWith({int? value, String? id}) {
    return GameTile(
      value: value ?? this.value,
      id: id ?? this.id,
    );
  }
}
```

**Benefits**:
- Predictable state changes
- Easy to detect changes
- Thread-safe
- Better for undo/redo

### 4. Animation Framework

**File**: `lib/widgets/animated_tile.dart`

Uses Flutter's animation framework:

```dart
// Smooth scale animation on tile appearance/merge
_scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
  CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
);
```

**Benefits**:
- Smooth, GPU-accelerated animations
- No jank
- Easy to customize

## Key Design Decisions

### 1. Tile Identification with Unique IDs

Each tile has a unique ID for animation purposes:

```dart
GameTile(
  value: 2,
  id: '${row}-${col}-${timestamp}', // Unique identifier
)
```

**Why**: Flutter's widget system needs stable keys to track tile animations. IDs ensure each tile maintains animation state across frames.

### 2. Grid as List<List<GameTile>>

```dart
List<List<GameTile>> grid; // 4x4 grid
```

**Why**: 
- Direct index access O(1)
- Easy to implement movement logic
- Straightforward to copy and modify

### 3. Undo History with Snapshots

```dart
class GameSnapshot {
  final List<List<int>> gridValues;  // Just values, not full tiles
  final int score;
}
```

**Why**:
- Stores only essential data (values + score)
- Limited to 20 moves for memory efficiency
- Can reconstruct GameState from snapshot

### 4. Haptic Feedback Integration

```dart
Future<void> _triggerHaptic() async {
  try {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      await Vibration.vibrate(duration: 15);
    }
  } catch (e) {
    // Graceful failure on unsupported devices
  }
}
```

**Why**:
- Enhance user feedback
- Gracefully handle devices without vibration
- No crashes on unsupported platforms

## Core Algorithm: Tile Movement and Merging

### Movement Logic

The movement algorithm works on a line (row/column):

1. **Compress**: Remove empty tiles
2. **Merge**: Combine adjacent equal tiles
3. **Pad**: Add empty tiles to fill space

```
Original: [2, 0, 2, 4]
Compress: [2, 2, 4]
Merge:    [4, 4]
Pad:      [4, 4, 0, 0]
```

### Movement in 4 Directions

- **Left**: Process rows directly
- **Right**: Reverse row, process, reverse back
- **Up**: Extract columns, process, put back
- **Down**: Extract columns reversed, process, put back

**Code**:
```dart
static (List<List<GameTile>>, int, bool) _moveLeft(grid) {
  for (int row = 0; row < 4; row++) {
    final (newRow, score, changed) = _compressAndMerge(grid[row]);
    grid[row] = newRow;
  }
}
```

### Complexity Analysis

- Movement: O(n²) where n=4 (constant time for fixed grid)
- New tile spawn: O(n²) to find empty position
- Game over check: O(n²) to scan entire grid

All operations are fast enough for real-time gameplay.

## State Management Flow

```
User Swipe
    ↓
GameScreen.onPanEnd()
    ↓
GameProvider.move(direction)
    ↓
GameLogic.move() [pure function]
    ↓
Update GameState
    ↓
notifyListeners()
    ↓
Consumer rebuilds
    ↓
Updated Grid Display
```

## File I/O and Persistence

**Best Score Persistence**:

```dart
Future<void> _updateBestScore() async {
  if (gameState.score > _bestScore) {
    _bestScore = gameState.score;
    await _prefs.setInt(_bestScoreKey, _bestScore);
  }
}
```

**Why SharedPreferences**:
- Simple key-value storage
- Perfect for small amounts of data
- Native performance
- Automatic encryption on Android

## Theming System

**Light and Dark Mode Support**:

```dart
class TileColors {
  static const Map<int, Color> _lightModeColors = {...};
  static const Map<int, Color> _darkModeColors = {...};
  
  static Color getColor(int value, {bool isDarkMode = false}) {
    final colorMap = isDarkMode ? _darkModeColors : _lightModeColors;
    return colorMap[value] ?? colorMap[2048]!;
  }
}
```

**Why Separate Maps**:
- Clear color management
- Easy to customize themes
- No magic numbers scattered in code

## Testing Considerations

### Unit Test Structure (Not included but recommended)

```dart
test('move left merges adjacent equal tiles', () {
  var grid = _createGrid([[2, 2, 0, 0], ...]);
  final (newGrid, score, changed) = GameLogic.move(grid, MoveDirection.left);
  
  expect(newGrid[0][0].value, 4);
  expect(score, 4);
  expect(changed, true);
});
```

### Why GameLogic is Testable

- No Flutter dependencies
- Pure functions (no side effects)
- Clear inputs and outputs
- No async operations

## Performance Optimizations

### 1. Efficient Widget Updates

- Use `Consumer` instead of `Provider.of` to limit rebuilds
- ValueKey on tiles to preserve animation state
- Only rebuild affected widgets

### 2. Animation Performance

- 150ms animation duration (fast enough to be smooth)
- Use `CurvedAnimation` for natural motion
- GPU-accelerated rendering

### 3. Memory Management

- Limit undo history to 20 moves
- Deep copy only when necessary
- Dispose AnimationController in dispose()

### 4. Startup Performance

- Async initialization of SharedPreferences in main()
- Pre-generate initial grid before rendering

## Code Quality Standards

### Naming Conventions

```dart
// Classes: PascalCase
class GameProvider extends ChangeNotifier { }

// Constants: camelCase with underscore prefix for private
static const String _bestScoreKey = 'best_score_2048';

// Methods/functions: camelCase
void move(MoveDirection direction) { }

// Variables: camelCase
int score = 0;
```

### Comment Style

```dart
/// Public API documentation
void move(MoveDirection direction) {
  // Implementation details
}

/// Detailed algorithm explanation
static (List<GameTile>, int, bool) _compressAndMerge(line) {
  // Step 1: Remove empty tiles
  // Step 2: Merge adjacent equal values
  // Step 3: Pad with empty tiles
}
```

### Error Handling

```dart
// Graceful fallback
Future<void> _triggerHaptic() async {
  try {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      await Vibration.vibrate(duration: 15);
    }
  } catch (e) {
    // Device doesn't support vibration - continue normally
  }
}
```

## Extending the Project

### Adding New Features

1. **New Game Mode**:
   - Extend `GameLogic` with mode-specific rules
   - Create new `GameProvider` subclass
   - Add UI in `game_screen.dart`

2. **Sound Effects**:
   - Add `just_audio` dependency
   - Call in `game_provider.dart` on move/merge
   - Load audio files in assets/

3. **Leaderboard**:
   - Extend `GameProvider` with cloud sync
   - Use Firebase or similar backend
   - Add leaderboard screen

4. **Undo Limit UI**:
   - Update UI to show remaining undos
   - Modify history management in `game_provider.dart`

## Debugging Tips

### Hot Reload Workflow

```bash
flutter run
# Make code changes
r   # Hot reload
```

### Enable Debug Logging

```dart
// In game_provider.dart
print('Score: ${gameState.score}, Grid: $grid');
```

### Use DevTools

```bash
flutter pub global activate devtools
devtools

# In another terminal
flutter run
# Then open browser to localhost:9100
```

## Common Pitfalls to Avoid

1. **Mutating Grid Directly**
   ```dart
   // ❌ WRONG: Direct mutation
   gameState.grid[0][0] = newTile;
   
   // ✅ RIGHT: Create new instance
   final newGrid = _copyGrid(gameState.grid);
   newGrid[0][0] = newTile;
   ```

2. **Forgetting notifyListeners()**
   ```dart
   // ❌ WRONG: State updates without notification
   gameState = gameState.copyWith(score: newScore);
   
   // ✅ RIGHT: Notify listeners of changes
   gameState = gameState.copyWith(score: newScore);
   notifyListeners();
   ```

3. **Not Handling Async Operations**
   ```dart
   // ❌ WRONG: Ignoring Future
   Vibration.vibrate(duration: 15);
   
   // ✅ RIGHT: Await or catch errors
   await Vibration.vibrate(duration: 15);
   ```

## Future Improvements

- [ ] Implement unit and widget tests
- [ ] Add sound effects with `just_audio`
- [ ] Cloud leaderboard integration
- [ ] Gesture customization options
- [ ] Tile animation customization
- [ ] Statistics tracking (games played, total moves, etc.)
- [ ] Support for 3x3, 5x5 grid sizes
- [ ] AI solver hint system

---

For questions or contributions, please refer to the main README.md
