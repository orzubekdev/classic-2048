# 2048 Game

A production-ready 2048 puzzle game built with Flutter. Classic gameplay with modern UI, smooth animations, and polished interactions.

## Features

- **Classic 2048 Gameplay**: Authentic tile-merging mechanics on a 4x4 grid
- **Smooth Animations**: Polished movement, merge, and spawn animations
- **Score Tracking**: Current score and best score (saved locally)
- **Dark Mode**: Toggle between light and dark themes
- **Haptic Feedback**: Subtle vibration on valid moves
- **Undo Functionality**: Undo up to 20 previous moves
- **Game Over Detection**: Automatic detection when no moves remain
- **Win Condition**: Celebrate reaching 2048 with option to continue playing
- **Responsive Design**: Optimized for all screen sizes
- **Performance Optimized**: Lightweight and smooth on low-end devices

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **Language**: Dart
- **State Management**: Provider
- **Persistence**: SharedPreferences
- **Haptics**: Vibration

## Installation

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)

### Steps

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd classic-2048
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## How to Play

### Objective
Merge tiles to create a tile with the value 2048. Keep playing after reaching 2048 to achieve higher scores.

### Controls
- **Swipe Up**: Move tiles upward
- **Swipe Down**: Move tiles downward
- **Swipe Left**: Move tiles to the left
- **Swipe Right**: Move tiles to the right

### Game Rules
1. Start with two tiles, each with a value of 2
2. Each swipe moves all tiles as far as possible in that direction
3. When two tiles with the same value touch, they merge into one tile with the combined value
4. A new tile (2 or 4) appears after each move
5. The game ends when the grid is full and no more moves are possible
6. Try to reach 2048 and beyond!

### Tips
- Plan ahead to avoid getting stuck
- Try to keep your high-value tiles in corners
- Combine smaller tiles to create space
- Use the undo feature strategically

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── game_tile.dart       # Game tile and state models
├── logic/
│   └── game_logic.dart      # Core game mechanics and move logic
├── providers/
│   └── game_provider.dart   # State management with Provider
├── screens/
│   └── game_screen.dart     # Main game screen UI
└── widgets/
    ├── animated_tile.dart   # Animated tile widget
    ├── game_grid.dart       # Game grid display widget
    └── tile_colors.dart     # Color scheme and theming
```

### Key Files

- **game_tile.dart**: Defines `GameTile` (single tile) and `GameState` (entire game state)
- **game_logic.dart**: Implements the 2048 algorithm including movement, merging, and game-over detection
- **game_provider.dart**: Manages game state, score persistence, and haptic feedback
- **game_screen.dart**: Main UI with score display, grid, and controls
- **animated_tile.dart**: Handles tile animations using Flutter's animation framework
- **tile_colors.dart**: Color palette supporting both light and dark modes

## Architecture

### Clean Architecture Principles

1. **Separation of Concerns**
   - Game logic isolated in `game_logic.dart`
   - UI components in `widgets/` and `screens/`
   - State management in `providers/`
   - Data models in `models/`

2. **State Management**
   - Centralized state in `GameProvider`
   - Reactive updates using Provider pattern
   - Minimal widget rebuilds through proper Consumer usage

3. **Performance Optimization**
   - Efficient grid copying during moves
   - Animated tiles with proper ValueKey for widget identity
   - Controlled animation durations
   - Memory-limited undo history (max 20 moves)

## Code Quality

- **Well-commented**: Important logic sections include detailed comments
- **Type-safe**: Full null-safety throughout the codebase
- **Consistent styling**: Follows Flutter and Dart conventions
- **Reusable components**: Widget composition with clear responsibilities
- **Error handling**: Graceful handling of device vibration unavailability

## Performance Considerations

- **Grid Operations**: O(n²) complexity for each move (n=4), optimized for quick execution
- **Animation Duration**: 150ms for smooth but quick tile animations
- **Memory Management**: Limited undo history prevents excessive memory usage
- **Vibration**: Gracefully handles devices without vibration support
- **State Updates**: Only rebuilds affected widgets using Consumer

## Future Enhancements

- Leaderboard with cloud sync
- Multiple difficulty levels / grid sizes
- Sound effects and background music
- Gesture swipe customization
- AI solver hint system
- Statistics and analytics
- Multiplayer mode

## Known Limitations

- Grid size is fixed at 4x4 (by original 2048 specification)
- Undo history limited to 20 moves for memory efficiency
- Vibration requires device support

## Troubleshooting

### App Won't Run
```bash
flutter clean
flutter pub get
flutter run
```

### Vibration Not Working
Some devices don't support haptic feedback. This is handled gracefully and won't crash the app.

### Performance Issues on Old Devices
- Reduce animation durations in the code
- Disable dark mode toggle to save resources
- Close background apps

## License

This project is open source and available under the MIT License.

## Credits

- Inspired by the original 2048 game by Gabriele Cirulli
- Built with Flutter and Dart
- Designed for clean, modern gameplay experience

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

**Enjoy the game! Challenge yourself to reach 2048 and beyond!** 🎮
