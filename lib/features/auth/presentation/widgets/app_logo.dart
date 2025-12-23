import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import 'sparkle_icon.dart';

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({
    super.key,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Main logo container
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(size * 0.27),
            boxShadow: AppShadows.logo,
          ),
          child: Center(
            child: Container(
              width: size * 0.53,
              height: size * 0.53,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryYellow,
                  width: size * 0.035,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                color: AppColors.primaryYellow,
                size: size * 0.33,
              ),
            ),
          ),
        ),

        // Sparkle decoration (top right)
        Positioned(
          top: -size * 0.08,
          right: -size * 0.08,
          child: SparkleIcon(
            size: size * 0.25,
            color: AppColors.white,
          ),
        ),
      ],
    );
  }
}
