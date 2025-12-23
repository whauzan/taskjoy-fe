import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class LoginDecorativeCircles extends StatelessWidget {
  const LoginDecorativeCircles({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Top right orange circle
        Positioned(
          top: -50,
          right: -60,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.dotOrange.withValues(alpha: 0.3),
            ),
          ),
        ),
        // Bottom left large teal circle
        Positioned(
          bottom: -100,
          left: -80,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.teal.withValues(alpha: 0.2),
            ),
          ),
        ),
        // Bottom right coral circle
        Positioned(
          bottom: 50,
          right: -30,
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.coral.withValues(alpha: 0.25),
            ),
          ),
        ),
        // Small white circle accent
        Positioned(
          top: 120,
          left: 20,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
            ),
          ),
        ),
      ],
    );
  }
}
