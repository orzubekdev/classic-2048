import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:classic_2048/logic/game_logic.dart';
import 'package:classic_2048/providers/game_provider.dart';
import 'package:classic_2048/widgets/game_grid.dart';
import 'package:classic_2048/widgets/tile_colors.dart';

/// Main game screen
class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late Offset _startPosition;
  late Offset _endPosition;

  @override
  Widget build(BuildContext context) => Consumer<GameProvider>(
    builder: (context, gameProvider, _) {
      final isDarkMode = gameProvider.isDarkMode;

      return Scaffold(
        backgroundColor: TileColors.getBackgroundColor(isDarkMode),
        appBar: _buildAppBar(context, gameProvider, isDarkMode),
        body: GestureDetector(
          onPanStart: (details) => _startPosition = details.globalPosition,
          onPanEnd: (details) {
            _endPosition = details.globalPosition;
            _handleSwipe();
          },
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Title
                    Text(
                      '2048',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Score board
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _ScoreTile(
                          title: 'Score',
                          value: gameProvider.gameState.score,
                          isDarkMode: isDarkMode,
                        ),
                        _ScoreTile(
                          title: 'Best',
                          value: gameProvider.bestScore,
                          isDarkMode: isDarkMode,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Game grid
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: GameGrid(
                        grid: gameProvider.gameState.grid,
                        isDarkMode: isDarkMode,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Game status and controls
                    if (gameProvider.gameState.isGameOver)
                      _GameOverSection(
                        gameProvider: gameProvider,
                        isDarkMode: isDarkMode,
                      )
                    else if (gameProvider.gameState.hasWon)
                      _GameWonSection(
                        gameProvider: gameProvider,
                        isDarkMode: isDarkMode,
                      )
                    else
                      _GameControlsSection(
                        gameProvider: gameProvider,
                        isDarkMode: isDarkMode,
                      ),

                    const SizedBox(height: 24),

                    // New Game Button
                    ElevatedButton.icon(
                      onPressed: () => gameProvider.newGame(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('New Game'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDarkMode
                            ? const Color(0xFF4CAF50)
                            : Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Undo Button
                    if (gameProvider.gameState.history.isNotEmpty)
                      TextButton.icon(
                        onPressed: () => gameProvider.undo(),
                        icon: const Icon(Icons.undo),
                        label: const Text('Undo Last Move'),
                        style: TextButton.styleFrom(
                          foregroundColor: isDarkMode
                              ? Colors.white70
                              : Colors.black54,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  /// Builds the app bar with title and dark mode toggle
  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    GameProvider gameProvider,
    bool isDarkMode,
  ) => AppBar(
    backgroundColor: TileColors.getBackgroundColor(isDarkMode),
    elevation: 0,
    title: const Text('2048 Game'),
    centerTitle: true,
    actions: [
      IconButton(
        icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
        onPressed: () => gameProvider.toggleDarkMode(),
        tooltip: isDarkMode ? 'Light Mode' : 'Dark Mode',
      ),
    ],
  );

  /// Handles swipe gestures and converts to game moves
  void _handleSwipe() {
    final dx = _endPosition.dx - _startPosition.dx;
    final dy = _endPosition.dy - _startPosition.dy;

    // Minimum swipe distance
    const minSwipeDistance = 50.0;

    if (dx.abs() > dy.abs()) {
      // Horizontal swipe
      if (dx.abs() > minSwipeDistance) {
        final direction = dx > 0 ? MoveDirection.right : MoveDirection.left;
        context.read<GameProvider>().move(direction);
      }
    } else {
      // Vertical swipe
      if (dy.abs() > minSwipeDistance) {
        final direction = dy > 0 ? MoveDirection.down : MoveDirection.up;
        context.read<GameProvider>().move(direction);
      }
    }
  }
}

/// Score tile widget showing score and label
class _ScoreTile extends StatelessWidget {
  const _ScoreTile({
    required this.title,
    required this.value,
    required this.isDarkMode,
  });
  final String title;
  final int value;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    decoration: BoxDecoration(
      color: isDarkMode ? const Color(0xFF2C2C2C) : const Color(0xFFBBBBBB),
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white54 : Colors.black54,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
      ],
    ),
  );
}

/// Game over section with retry prompt
class _GameOverSection extends StatelessWidget {
  const _GameOverSection({
    required this.gameProvider,
    required this.isDarkMode,
  });
  final GameProvider gameProvider;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: isDarkMode ? const Color(0xFF2C2C2C) : Colors.grey[200],
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        Text(
          'Game Over!',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'No more moves available',
          style: TextStyle(
            fontSize: 14,
            color: isDarkMode ? Colors.white54 : Colors.black54,
          ),
        ),
      ],
    ),
  );
}

/// Game won section with option to continue
class _GameWonSection extends StatelessWidget {
  const _GameWonSection({required this.gameProvider, required this.isDarkMode});
  final GameProvider gameProvider;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: isDarkMode ? const Color(0xFF2C2C2C) : Colors.grey[200],
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        Text(
          'You Won! 🎉',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'You reached 2048!',
          style: TextStyle(
            fontSize: 14,
            color: isDarkMode ? Colors.white54 : Colors.black54,
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: gameProvider.continueAfterWin,
          style: ElevatedButton.styleFrom(
            backgroundColor: isDarkMode
                ? const Color(0xFF4CAF50)
                : Colors.green,
            foregroundColor: Colors.white,
          ),
          child: const Text('Continue Playing'),
        ),
      ],
    ),
  );
}

/// Game controls hint section
class _GameControlsSection extends StatelessWidget {
  const _GameControlsSection({
    required this.gameProvider,
    required this.isDarkMode,
  });
  final GameProvider gameProvider;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: isDarkMode ? const Color(0xFF2C2C2C) : Colors.grey[200],
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      'Swipe to move tiles',
      style: TextStyle(
        fontSize: 14,
        color: isDarkMode ? Colors.white54 : Colors.black54,
      ),
    ),
  );
}
