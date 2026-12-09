import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

/// Row widget for order breakdowns, invoices, and ticket details.
/// Shows label on the left and value on the right.
class OrderDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;
  final Color? labelColor;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;

  const OrderDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
    this.labelColor,
    this.labelStyle,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: labelStyle ??
                  VeriaTextStyles.bodyMedium.copyWith(
                    color: labelColor ?? VeriaColors.textSecondary,
                    fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                  ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.end,
            style: valueStyle ??
                VeriaTextStyles.bodyMedium.copyWith(
                  color: valueColor ?? VeriaColors.textPrimary,
                  fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
