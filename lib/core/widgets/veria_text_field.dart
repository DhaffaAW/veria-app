import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

/// Standard input field for Veria app.
/// OutlineInputBorder with 8px radius, border Color(0xFFE0E0E0), focused primary.
class VeriaTextField extends StatelessWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? prefixText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool readOnly;
  final bool obscureText;
  final int maxLines;
  final bool enabled;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final VoidCallback? onTap;
  final String? helperText;
  final String? initialValue;

  const VeriaTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.prefixText,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.onFieldSubmitted,
    this.readOnly = false,
    this.obscureText = false,
    this.maxLines = 1,
    this.enabled = true,
    this.textInputAction,
    this.focusNode,
    this.onTap,
    this.helperText,
    this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: VeriaTextStyles.label.copyWith(
              color: enabled ? VeriaColors.textPrimary : VeriaColors.textDisabled,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
        ],
        TextFormField(
          controller: controller,
          initialValue: initialValue,
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          readOnly: readOnly,
          obscureText: obscureText,
          maxLines: maxLines,
          enabled: enabled,
          textInputAction: textInputAction,
          focusNode: focusNode,
          onTap: onTap,
          style: VeriaTextStyles.bodyMedium.copyWith(
            color: enabled ? VeriaColors.textPrimary : VeriaColors.textDisabled,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: VeriaTextStyles.bodyMedium.copyWith(
              color: VeriaColors.textDisabled,
            ),
            helperText: helperText,
            helperStyle: VeriaTextStyles.bodySmall.copyWith(
              color: VeriaColors.textSecondary,
            ),
            prefixText: prefixText,
            prefixStyle: VeriaTextStyles.bodyMedium.copyWith(
              color: VeriaColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            filled: !enabled,
            fillColor: enabled ? VeriaColors.backgroundLight : VeriaColors.surfaceLight,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: VeriaColors.border,
                width: 1.0,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: VeriaColors.border,
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: VeriaColors.primary,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: VeriaColors.error,
                width: 1.0,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: VeriaColors.error,
                width: 1.5,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: VeriaColors.border,
                width: 1.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
