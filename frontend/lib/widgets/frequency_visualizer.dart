import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class FrequencyVisualizer extends StatefulWidget {
  final int barCount;
  final double height;
  final bool isPlaying;

  const FrequencyVisualizer({
    super.key,
    this.barCount = 18,
    this.height = 36,
    this.isPlaying = true,
  });

  @override
  State<FrequencyVisualizer> createState() => _FrequencyVisualizerState();
}

class _FrequencyVisualizerState extends State<FrequencyVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(widget.barCount, (index) {
            final phase = (index / widget.barCount) * 2 * pi;
            double factor = widget.isPlaying
                ? (sin(_controller.value * 2 * pi + phase).abs() * 0.7 + 0.3)
                : 0.2;
            factor = factor.clamp(0.15, 1.0);

            final color = index % 3 == 0
                ? AppColors.primary
                : (index % 3 == 1 ? AppColors.tertiary : AppColors.secondaryContainer);

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              width: 3.2,
              height: widget.height * factor,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        );
      },
    );
  }
}
