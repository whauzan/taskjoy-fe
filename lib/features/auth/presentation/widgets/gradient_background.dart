import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum GradientType { welcome, register }

class GradientBackground extends StatelessWidget {
  final Widget child;
  final GradientType type;

  const GradientBackground({
    super.key,
    required this.child,
    this.type = GradientType.welcome,
  });

  LinearGradient get _gradient {
    switch (type) {
      case GradientType.welcome:
        return AppColors.welcomeGradient;
      case GradientType.register:
        return AppColors.registerGradient;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: _gradient,
      ),
      child: child,
    );
  }
}
