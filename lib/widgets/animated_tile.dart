import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:classic_2048/models/game_tile.dart';
import 'package:classic_2048/widgets/tile_colors.dart';

/// Animated tile widget for the 2048 game
/// Displays a single tile with smooth animations for appearance and movement
class AnimatedGameTile extends StatefulWidget {
  const AnimatedGameTile({
    required this.tile,
    required this.isDarkMode,
    Key? key,
    this.duration = const Duration(milliseconds: 150),
    this.onAnimationComplete,
  }) : super(key: key);
  final GameTile tile;
  final bool isDarkMode;
  final Duration duration;
  final VoidCallback? onAnimationComplete;

  @override
  State<AnimatedGameTile> createState() => _AnimatedGameTileState();
}

class _AnimatedGameTileState extends State<AnimatedGameTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimation();
  }

  @override
  void didUpdateWidget(AnimatedGameTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Restart animation if tile value changed (merge effect)
    if (oldWidget.tile.value != widget.tile.value) {
      _controller.forward(from: 0.0);
    }
  }

  void _setupAnimation() {
    _controller = AnimationController(duration: widget.duration, vsync: this);

    // Scale animation: starts at 0.8, scales to 1.1 on new/merge, back to 1.0
    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    // Opacity animation: fades in
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _controller.forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tile.isEmpty) {
      return const SizedBox.expand();
    }

    final color = TileColors.getColor(
      widget.tile.value,
      isDarkMode: widget.isDarkMode,
    );
    final textColor = TileColors.getTextColor(
      widget.tile.value,
      isDarkMode: widget.isDarkMode,
    );

    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _opacityAnimation,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: ui.Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              widget.tile.value.toString(),
              style: TextStyle(
                fontSize: _getFontSize(widget.tile.value),
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Calculates font size based on tile value
  /// Larger numbers use smaller font to fit
  double _getFontSize(int value) {
    if (value < 100) return 32;
    if (value < 1000) return 28;
    if (value < 10000) return 24;
    return 20;
  }
}
