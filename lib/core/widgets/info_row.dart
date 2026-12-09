import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

/// Small icon + text information row.
/// Commonly used for displaying date, venue, location, organizer info.
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? iconColor;
  final TextStyle? textStyle;
  final double iconSize;
  final double spacing;
  final int maxLines;

  const InfoRow({
    super.key,
    required this.icon,
    required this.text,
    this.iconColor,
    this.textStyle,
    this.iconSize = 16.0,
    this.spacing = 6.0,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: iconSize,
          color: iconColor ?? VeriaColors.textSecondary,
        ),
        SizedBox(width: spacing),
        Flexible(
          child: Text(
            text,
            style: textStyle ??
                VeriaTextStyles.bodySmall.copyWith(
                  color: VeriaColors.textSecondary,
                ),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
