import 'package:flutter/material.dart';
import 'package:classic_2048/models/game_tile.dart';
import 'package:classic_2048/widgets/animated_tile.dart';
import 'package:classic_2048/widgets/tile_colors.dart';

/// The main game grid widget that displays the 4x4 tile layout
class GameGrid extends StatelessWidget {
  const GameGrid({required this.grid, required this.isDarkMode, Key? key})
    : super(key: key);
  final List<List<GameTile>> grid;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: TileColors.getGridColor(isDarkMode),
      borderRadius: BorderRadius.circular(12),
    ),
    padding: const EdgeInsets.all(12),
    child: GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.0,
      ),
      itemCount: 16,
      itemBuilder: (context, index) {
        final row = index ~/ 4;
        final col = index % 4;
        final tile = grid[row][col];

        return AnimatedGameTile(
          key: ValueKey('${tile.id}-${tile.value}'),
          tile: tile,
          isDarkMode: isDarkMode,
        );
      },
    ),
  );
}
