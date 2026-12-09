import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

/// Top app bar with Veria branding, flat styling, and 1px bottom border.
class VeriaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBrand;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final PreferredSizeWidget? bottom;
  final double height;

  const VeriaAppBar({
    super.key,
    this.title,
    this.showBrand = false,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.bottom,
    this.height = kToolbarHeight,
  });

  /// Factory constructor for the main branded app bar with the Veria logo.
  factory VeriaAppBar.brand({
    Key? key,
    List<Widget>? actions,
    PreferredSizeWidget? bottom,
  }) {
    return VeriaAppBar(
      key: key,
      showBrand: true,
      actions: actions,
      bottom: bottom,
      automaticallyImplyLeading: false,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        height + (bottom?.preferredSize.height ?? 0.0),
      );

  Widget _buildBrandLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: VeriaColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Icon(
              Icons.confirmation_number_rounded,
              color: VeriaColors.backgroundLight,
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Veria',
          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: VeriaColors.primary,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget? titleWidget;
    if (showBrand) {
      titleWidget = _buildBrandLogo();
    } else if (title != null) {
      titleWidget = Text(
        title!,
        style: VeriaTextStyles.heading3,
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: VeriaColors.backgroundLight,
        border: Border(
          bottom: BorderSide(
            color: VeriaColors.border,
            width: 1.0,
          ),
        ),
      ),
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: automaticallyImplyLeading,
        leading: leading,
        iconTheme: const IconThemeData(
          color: VeriaColors.textPrimary,
        ),
        title: titleWidget,
        actions: actions != null
            ? [
                ...actions!,
                const SizedBox(width: 8),
              ]
            : null,
        bottom: bottom,
      ),
    );
  }
}
