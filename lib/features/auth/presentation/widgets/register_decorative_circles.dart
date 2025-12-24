import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class RegisterDecorativeCircles extends StatelessWidget {
  const RegisterDecorativeCircles({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Top right teal circle
        Positioned(
          top: -60,
          right: -50,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.teal.withValues(alpha: 0.2),
            ),
          ),
        ),
        // Bottom left large yellow circle
        Positioned(
          bottom: -80,
          left: -60,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryYellow.withValues(alpha: 0.25),
            ),
          ),
        ),
        // Bottom right teal circle
        Positioned(
          bottom: 80,
          right: -40,
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.teal.withValues(alpha: 0.15),
            ),
          ),
        ),
        // Small white circle accent top left
        Positioned(
          top: 100,
          left: 30,
          child: Container(
            width: 50,
            height: 50,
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
