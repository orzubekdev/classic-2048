# Getting Started with 2048 Game

This guide will help you set up and run the 2048 game Flutter project.

## Prerequisites

Before you start, ensure you have the following installed:

- **Flutter SDK**: Version 3.0.0 or higher
  - Download from: https://flutter.dev/docs/get-started/install
  - Verify installation: `flutter doctor`

- **Dart SDK**: Included with Flutter
  - Verify: `dart --version`

- **IDE/Editor**:
  - Visual Studio Code with Flutter extension
  - Android Studio with Flutter plugin
  - Or any text editor of your choice

## Project Setup

### 1. Install Dependencies

Navigate to the project directory and run:

```bash
flutter pub get
```

This downloads all required packages including:
- `provider` - For state management
- `shared_preferences` - For saving best scores
- `vibration` - For haptic feedback

### 2. Verify Setup

Run the analyzer to check for any issues:

```bash
flutter analyze
```

All files should pass linting rules defined in `analysis_options.yaml`.

## Running the App

### On Android

```bash
flutter run
```

Or with a specific device:

```bash
flutter run -d <device-id>
```

To see available devices:

```bash
flutter devices
```

### On iOS (macOS only)

```bash
flutter run
```

The first run may take longer as it builds the iOS app.

### On Web

```bash
flutter run -d chrome
```

Or edge:

```bash
flutter run -d edge
```

### On Desktop (Windows/macOS/Linux)

```bash
flutter run -d windows
flutter run -d macos
flutter run -d linux
```

## Project Structure Explained

```
lib/
├── main.dart                     # Application entry point
│
├── models/
│   └── game_tile.dart           # Data models (GameTile, GameState, GameSnapshot)
│
├── logic/
│   └── game_logic.dart          # Core game algorithms
│                                # - Movement calculations
│                                # - Tile merging logic
│                                # - Game over detection
│
├── providers/
│   └── game_provider.dart       # State management with Provider
│                                # - Manages game state
│                                # - Handles score persistence
│                                # - Triggers haptic feedback
│
├── screens/
│   └── game_screen.dart         # Main game UI screen
│                                # - Score display
│                                # - Grid rendering
│                                # - Swipe gesture handling
│
└── widgets/
    ├── animated_tile.dart       # Individual tile widget with animations
    ├── game_grid.dart           # 4x4 grid display
    └── tile_colors.dart         # Color palette and theming
```

## Key Files Overview

### game_tile.dart
Defines data models:
- `GameTile`: Represents a single tile (value + unique ID)
- `GameState`: Represents entire game state (grid, score, best score, etc.)
- `GameSnapshot`: Stores historical game state for undo functionality

### game_logic.dart
Contains the core game logic:
- `GameLogic.move()`: Handles tile movement in any direction
- `GameLogic.spawnNewTile()`: Spawns a new tile at random empty position
- `GameLogic.isGameOver()`: Checks if no more moves are possible
- `GameLogic.hasWon()`: Checks if player reached 2048

### game_provider.dart
State management:
- Inherits from `ChangeNotifier` for reactive updates
- Manages game state using Provider pattern
- Persists best score using SharedPreferences
- Handles haptic feedback

### game_screen.dart
UI implementation:
- Displays score board (current + best)
- Renders game grid
- Handles swipe gestures
- Shows game status (playing/won/game over)

## Development Tips

### Hot Reload

While running the app, press `R` in the terminal to hot reload without restarting:

```bash
flutter run
r   # Hot reload
R   # Hot restart (rebuilds everything)
q   # Quit
```

### Debugging

Enable debug mode (default):

```bash
flutter run
```

With verbose logging:

```bash
flutter run -v
```

Attach debugger to running app:

```bash
flutter attach
```

### Code Analysis

Check for lint violations:

```bash
flutter analyze
```

Format code according to Dart style guide:

```bash
dart format lib/
```

## Common Issues & Solutions

### Issue: "Flutter command not found"

**Solution**: Add Flutter to your PATH:

```bash
# Linux/macOS
export PATH="$PATH:[/path/to/flutter/bin]"

# Windows (use Environment Variables)
setx PATH "%PATH%;C:\path\to\flutter\bin"
```

### Issue: "No connected devices"

**Solution**: 
- Connect a physical device via USB, or
- Start an Android emulator: `flutter emulators --launch <emulator-id>`

### Issue: "Gradle build failed"

**Solution**:

```bash
flutter clean
flutter pub get
flutter run
```

### Issue: "Pod install failed" (iOS)

**Solution**:

```bash
cd ios
rm Podfile.lock
pod install
cd ..
flutter run
```

## Building for Release

### Android APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-app.apk`

### Android App Bundle (for Google Play)

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### iOS IPA

```bash
flutter build ios --release
```

Output: `build/ios/iphoneos/Runner.app`

### Web

```bash
flutter build web --release
```

Output: `build/web/`

## Testing

### Unit Tests

Create a test file in `test/` directory and run:

```bash
flutter test
```

### Integration Tests

For integration tests, follow Flutter's testing documentation:
https://flutter.dev/docs/testing/integration-tests

## Performance Optimization Tips

1. **Use const constructors** where possible
2. **Avoid rebuilding entire widget tree** - use Consumer wisely
3. **Limit animation durations** for performance
4. **Profile app with DevTools**:
   ```bash
   flutter pub global activate devtools
   devtools
   ```

## Platform-Specific Setup

### Android Development
- Android SDK 21+ required
- Configure in `android/app/build.gradle`
- Check `android/local.properties` for SDK path

### iOS Development
- macOS 10.15+ required
- Xcode 12+ required
- CocoaPods for dependency management

### Web Development
- Chrome 84+ or Firefox 76+
- Build outputs in `build/web/`

## Code Conventions

- **Naming**: camelCase for variables/functions, PascalCase for classes
- **Comments**: Document public methods and complex logic
- **Format**: Use 2-space indentation (Dart default)
- **Analysis**: Follow rules in `analysis_options.yaml`

## Useful Commands Reference

```bash
# Setup
flutter pub get              # Install dependencies
flutter analyze              # Check for lint errors
dart format lib/             # Format code

# Development
flutter run                  # Run app
flutter run -v               # Verbose mode
flutter attach               # Attach debugger

# Testing
flutter test                 # Run unit tests
flutter test --coverage      # Generate coverage report

# Building
flutter build apk            # Android APK
flutter build appbundle      # Android App Bundle
flutter build ios            # iOS app
flutter build web            # Web app

# Maintenance
flutter clean                # Clean build artifacts
flutter pub upgrade          # Update dependencies
flutter pub outdated         # Check for updates
```

## Resources

- **Flutter Docs**: https://flutter.dev/docs
- **Dart Docs**: https://dart.dev/guides
- **Provider Package**: https://pub.dev/packages/provider
- **Flutter Community**: https://flutter.dev/community

## Next Steps

1. Run the game: `flutter run`
2. Test on different devices
3. Modify colors in `tile_colors.dart`
4. Adjust animation durations for your preference
5. Add new features as desired

Happy coding! 🎮
