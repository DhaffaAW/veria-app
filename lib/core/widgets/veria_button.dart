import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

/// Primary filled button for Veria app.
/// Full-width by default, height 52px, radius 12px.
class VeriaButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final Widget? icon;
  final double height;

  const VeriaButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.fullWidth = true,
    this.icon,
    this.height = 52.0,
  });

  @override
  Widget build(BuildContext context) {
    final isButtonEnabled = onPressed != null && !isLoading;

    final Widget buttonContent = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(VeriaColors.backgroundLight),
            ),
          )
        : icon != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon!,
                  const SizedBox(width: 8),
                  Text(
                    text,
                    style: VeriaTextStyles.label.copyWith(
                      color: VeriaColors.backgroundLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            : Text(
                text,
                style: VeriaTextStyles.label.copyWith(
                  color: VeriaColors.backgroundLight,
                  fontWeight: FontWeight.w600,
                ),
              );

    final Widget button = SizedBox(
      height: height,
      width: fullWidth ? double.infinity : null,
      child: ElevatedButton(
        onPressed: isButtonEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: VeriaColors.primary,
          foregroundColor: VeriaColors.backgroundLight,
          disabledBackgroundColor: VeriaColors.border,
          disabledForegroundColor: VeriaColors.textDisabled,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: buttonContent,
      ),
    );

    return button;
  }
}

/// Outlined button for Veria app.
/// Full-width by default, height 52px, radius 12px.
class VeriaOutlinedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final Widget? icon;
  final double height;
  final Color? borderColor;
  final Color? textColor;

  const VeriaOutlinedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.fullWidth = true,
    this.icon,
    this.height = 52.0,
    this.borderColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBorderColor = borderColor ?? VeriaColors.primary;
    final effectiveTextColor = textColor ?? VeriaColors.primary;
    final isButtonEnabled = onPressed != null && !isLoading;

    final Widget buttonContent = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(effectiveTextColor),
            ),
          )
        : icon != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon!,
                  const SizedBox(width: 8),
                  Text(
                    text,
                    style: VeriaTextStyles.label.copyWith(
                      color: isButtonEnabled
                          ? effectiveTextColor
                          : VeriaColors.textDisabled,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            : Text(
                text,
                style: VeriaTextStyles.label.copyWith(
                  color: isButtonEnabled
                      ? effectiveTextColor
                      : VeriaColors.textDisabled,
                  fontWeight: FontWeight.w600,
                ),
              );

    return SizedBox(
      height: height,
      width: fullWidth ? double.infinity : null,
      child: OutlinedButton(
        onPressed: isButtonEnabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: effectiveTextColor,
          disabledForegroundColor: VeriaColors.textDisabled,
          side: BorderSide(
            color: isButtonEnabled ? effectiveBorderColor : VeriaColors.border,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: buttonContent,
      ),
    );
  }
}
