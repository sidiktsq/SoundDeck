import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class AmbientBackground extends StatelessWidget {
  final Widget child;

  const AmbientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        // Base canvas
        Container(color: AppColors.surface),

        // Top-left lavender glow
        Positioned(
          top: -60,
          left: -40,
          child: Container(
            width: size.width * 0.7,
            height: size.width * 0.7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryFixedDim.withOpacity(0.45),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Right periwinkle/cyan glow
        Positioned(
          top: size.height * 0.25,
          right: -50,
          child: Container(
            width: size.width * 0.65,
            height: size.width * 0.65,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.secondaryContainer.withOpacity(0.35),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Bottom cyan glow
        Positioned(
          bottom: -40,
          left: size.width * 0.2,
          child: Container(
            width: size.width * 0.8,
            height: size.width * 0.8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.tertiaryFixedDim.withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Foreground content
        SafeArea(child: child),
      ],
    );
  }
}
