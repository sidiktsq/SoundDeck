import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class VuMeter extends StatelessWidget {
  final int score; // 0 to 4
  final String label;

  const VuMeter({
    super.key,
    required this.score,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Complexity',
              style: TextStyle(fontSize: 11, color: AppColors.outline),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: List.generate(4, (index) {
            final active = index < score;
            Color barColor = AppColors.surfaceContainerHighest;
            if (active) {
              if (score == 1) barColor = AppColors.error;
              else if (score == 2) barColor = const Color(0xFFFBBC05);
              else if (score == 3) barColor = AppColors.primary;
              else barColor = AppColors.success;
            }

            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: index < 3 ? 4 : 0),
                height: 5,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
