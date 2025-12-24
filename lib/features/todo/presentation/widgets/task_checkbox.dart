import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class TaskCheckbox extends StatelessWidget {
  final bool isChecked;
  final VoidCallback onToggle;
  final double size;

  const TaskCheckbox({
    super.key,
    required this.isChecked,
    required this.onToggle,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isChecked ? AppColors.teal : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: isChecked ? AppColors.teal : AppColors.border,
            width: 2,
          ),
        ),
        child: isChecked
            ? Icon(
                Icons.check,
                color: AppColors.white,
                size: size * 0.6,
              )
            : null,
      ),
    );
  }
}
