# Developer Quick Reference

Fast lookup guide for common development tasks.

## 🚀 Essential Commands

```bash
# Setup & Installation
flutter pub get              # Install dependencies
flutter doctor              # Check environment

# Development
flutter run                 # Run app
flutter run -v              # Verbose mode
flutter clean               # Clean build

# Code Quality
flutter analyze             # Check for lint errors
dart format lib/            # Format code
flutter test                # Run tests

# Building
flutter build apk           # Android APK
flutter build appbundle     # Android App Bundle (Play Store)
flutter build ios           # iOS app
flutter build web           # Web version

# Debugging
flutter run --debug         # Debug mode (default)
flutter run --release       # Release mode
flutter run -d <device>     # Specific device
flutter devices             # List connected devices
```

## 📁 Project Structure at a Glance

```
lib/
├── main.dart                  # Entry point → App setup
├── models/game_tile.dart      # Data classes → GameTile, GameState
├── logic/game_logic.dart      # Pure game functions → move(), spawn()
├── providers/game_provider.dart   # State management → ChangeNotifier
├── screens/game_screen.dart   # UI screen → Game interface
└── widgets/
    ├── animated_tile.dart     # Tile with animations
    ├── game_grid.dart         # 4x4 grid display
    └── tile_colors.dart       # Colors and themes
```

## 🎮 Key Classes & Methods

### GameLogic (Pure Functions)
```dart
// Movement
(newGrid, score, changed) = GameLogic.move(grid, direction);

// Check conditions
bool isOver = GameLogic.isGameOver(grid);
bool won = GameLogic.hasWon(grid);

// Spawn
newGrid = GameLogic.spawnNewTile(grid);
```

### GameProvider (State Management)
```dart
// Moves
bool moved = await provider.move(direction);

// Game control
provider.newGame();
provider.undo();
provider.continueAfterWin();

// Theme
provider.toggleDarkMode();
```

### GameState (Data Model)
```dart
gameState.grid          // List<List<GameTile>>
gameState.score         // int
gameState.bestScore     // int
gameState.isGameOver    // bool
gameState.hasWon        // bool
gameState.history       // List<GameSnapshot>
```

## 🔧 File Quick Reference

### To change...

| What | File | Location |
|------|------|----------|
| Colors | `tile_colors.dart` | `_lightModeColors` map |
| Animation speed | `animated_tile.dart` | `duration` parameter |
| Game algorithm | `game_logic.dart` | `_compressAndMerge()` |
| Grid size | `game_logic.dart` | `gridSize = 4` |
| Win condition | `game_logic.dart` | `winCondition = 2048` |
| UI layout | `game_screen.dart` | Widget tree |
| Theme colors | `tile_colors.dart` | Color maps |
| Initial tiles | `game_provider.dart` | `_startNewGame()` |

## 💡 Common Patterns

### Use Consumer for Widget Rebuilds
```dart
Consumer<GameProvider>(
  builder: (context, provider, _) {
    return GameGrid(grid: provider.gameState.grid);
  },
)
```

### Listen to Provider Changes
```dart
context.read<GameProvider>().move(direction);
```

### Handle Async Operations
```dart
await gameProvider.move(direction);
```

### Create Immutable Copy
```dart
gameState = gameState.copyWith(score: newScore);
```

## 🎨 Color Codes

Common colors used in the game:

| Value | Light Color | Dark Color |
|-------|-------------|-----------|
| 2 | `#EEE4DA` | `#403D35` |
| 4 | `#EDE0C8` | `#524B45` |
| 8 | `#F2B179` | `#F2B179` |
| 16 | `#F59563` | `#F59563` |
| 64 | `#F65E3B` | `#F65E3B` |
| 256 | `#EDCC61` | `#EDCC61` |
| 2048 | `#EDC22E` | `#EDC22E` |

## 🐛 Debug Tricks

### Add Logging
```dart
print('Grid: $grid');
print('Score: ${gameState.score}');
```

### Check Provider State
```dart
final provider = context.read<GameProvider>();
print(provider.gameState);
```

### Hot Reload Shortcut
```
In terminal: r (hot reload)
In terminal: R (hot restart)
In terminal: q (quit)
```

### Use DevTools
```bash
flutter pub global activate devtools
devtools
flutter run
# Open http://localhost:9100 in browser
```

## 📊 Performance Checklist

- [ ] Animations run at 60fps
- [ ] No unnecessary rebuilds (check Consumer usage)
- [ ] Memory under 100MB
- [ ] Startup time < 3 seconds
- [ ] No jank or stuttering
- [ ] Haptic feedback works
- [ ] All gestures responsive

## 🧪 Testing Essentials

### Unit Test Template
```dart
test('game logic test', () {
  var grid = createTestGrid();
  final (newGrid, score, changed) = GameLogic.move(grid, MoveDirection.left);
  expect(newGrid[0][0].value, 4);
});
```

### Widget Test Template
```dart
testWidgets('tile renders correctly', (WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  expect(find.text('2048'), findsOneWidget);
});
```

## 📋 Code Review Checklist

When reviewing code changes:

- [ ] Follows naming conventions (camelCase, PascalCase)
- [ ] Proper error handling
- [ ] No unused imports
- [ ] Comments on complex logic
- [ ] No hardcoded values
- [ ] Proper null safety
- [ ] Efficient algorithms
- [ ] No memory leaks

## 🚨 Common Issues

| Issue | Solution |
|-------|----------|
| "Class not found" | Run `flutter pub get` |
| Lint errors | Run `flutter analyze` |
| Hot reload fails | Use `R` (hot restart) |
| Device not found | Run `flutter devices` |
| Slow build | Run `flutter clean` first |
| Animation jank | Reduce animation duration |
| Memory leak | Check dispose() methods |

## 📱 Testing on Devices

```bash
# List devices
flutter devices

# Run on specific device
flutter run -d emulator-5554
flutter run -d iPhone

# Run on all devices
flutter run -d all
```

## 🔐 Code Conventions

### Naming
```dart
// Classes: PascalCase
class GameProvider { }

// Methods/functions: camelCase
void startGame() { }

// Variables: camelCase
int currentScore = 0;

// Constants: UPPER_SNAKE_CASE (in Dart, usually camelCase with const)
static const String bestScoreKey = 'best_score';
```

### Formatting
```dart
// 2-space indentation
if (condition) {
  // code
}

// One import per line
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// 80-character line limit (soft)
```

## 🔍 Find & Replace Patterns

### Find all GameState usages
```
gameState\.[a-zA-Z_]+
```

### Find all GestureDetector
```
GestureDetector
```

### Find TODO comments
```
// TODO:
```

## 📚 Documentation References

| Topic | File |
|-------|------|
| Setup | [GETTING_STARTED.md](GETTING_STARTED.md) |
| Architecture | [DEVELOPMENT.md](DEVELOPMENT.md) |
| Features | [FEATURES.md](FEATURES.md) |
| Strategy | [GAME_GUIDE.md](GAME_GUIDE.md) |

## ⚡ Performance Tips

1. **Minimize rebuilds** - Use Provider Consumer wisely
2. **Cache computations** - Avoid repeated calculations
3. **Limit animations** - Keep animation duration reasonable
4. **Manage memory** - Limit undo history
5. **Use const** - Make widgets const where possible

## 🎯 Git Workflow

```bash
# Create feature branch
git checkout -b feature/new-feature

# Commit changes
git add .
git commit -m "Add new feature"

# Push and create PR
git push origin feature/new-feature
```

## 📞 Quick Help Links

- **Flutter Docs**: https://flutter.dev/docs
- **Dart Docs**: https://dart.dev/guides
- **Provider Docs**: https://pub.dev/packages/provider
- **Material Design**: https://material.io/

---

**Tip**: Bookmark this page for quick reference during development!

Last Updated: May 2026
