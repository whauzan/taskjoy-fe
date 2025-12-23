import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, outline, text }

enum AppButtonSize { small, medium, large }

enum AppButtonIconPosition { left, right }

class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final AppButtonIconPosition iconPosition;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.isLoading = false,
    this.isFullWidth = false,
    this.icon,
    this.iconPosition = AppButtonIconPosition.left,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  EdgeInsets get _padding {
    switch (widget.size) {
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 10);
      case AppButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 28, vertical: 14);
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 48, vertical: 16);
    }
  }

  TextStyle get _textStyle {
    switch (widget.size) {
      case AppButtonSize.small:
        return AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700);
      case AppButtonSize.medium:
        return AppTextStyles.buttonMedium;
      case AppButtonSize.large:
        return AppTextStyles.buttonLarge;
    }
  }

  Color get _backgroundColor {
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return AppColors.primaryYellow;
      case AppButtonVariant.secondary:
        return AppColors.teal;
      case AppButtonVariant.outline:
      case AppButtonVariant.text:
        return AppColors.white;
    }
  }

  Color get _foregroundColor {
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return AppColors.white;
      case AppButtonVariant.secondary:
        return AppColors.white;
      case AppButtonVariant.outline:
        return AppColors.primaryYellow;
      case AppButtonVariant.text:
        return AppColors.primaryYellow;
    }
  }

  BoxBorder? get _border {
    if (widget.variant == AppButtonVariant.outline) {
      return Border.all(color: AppColors.primaryYellow, width: 2);
    }
    return null;
  }

  List<BoxShadow>? get _shadow {
    if (widget.variant == AppButtonVariant.text) {
      return null;
    }
    if (_isPressed) {
      return AppShadows.buttonPressed;
    }
    return AppShadows.button;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.isLoading ? null : widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: widget.isFullWidth ? double.infinity : null,
        padding: _padding,
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: _border,
          boxShadow: _shadow,
        ),
        transform: _isPressed
            ? Matrix4.translationValues(0.0, 2.0, 0.0)
            : Matrix4.identity(),
        child: Row(
          mainAxisSize:
              widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.isLoading)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(_foregroundColor),
                ),
              )
            else ...[
              if (widget.icon != null &&
                  widget.iconPosition == AppButtonIconPosition.left) ...[
                Icon(widget.icon, color: _foregroundColor, size: 20),
                const SizedBox(width: 8),
              ],
              Text(
                widget.text,
                style: _textStyle.copyWith(color: _foregroundColor),
              ),
              if (widget.icon != null &&
                  widget.iconPosition == AppButtonIconPosition.right) ...[
                const SizedBox(width: 8),
                Icon(widget.icon, color: _foregroundColor, size: 20),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
