import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

ThemeData buildVeriaTheme() {
  final base = ThemeData.light(useMaterial3: true);

  return base.copyWith(
    colorScheme: ColorScheme.fromSeed(
      seedColor: VeriaColors.primary,
      primary: VeriaColors.primary,
      onPrimary: Colors.white,
      secondary: VeriaColors.primaryLight,
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: VeriaColors.textPrimary,
      error: VeriaColors.error,
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: VeriaColors.backgroundLight,
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: VeriaColors.textPrimary,
      displayColor: VeriaColors.textPrimary,
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: VeriaColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: VeriaColors.textPrimary,
      ),
      shape: const Border(
        bottom: BorderSide(color: VeriaColors.border, width: 1),
      ),
      centerTitle: false,
      iconTheme: const IconThemeData(color: VeriaColors.textPrimary),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: VeriaColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 0,
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: VeriaColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: VeriaColors.primary,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: VeriaColors.primary, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: VeriaColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: VeriaColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: VeriaColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: VeriaColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: VeriaColors.error, width: 1.5),
      ),
      labelStyle: GoogleFonts.inter(fontSize: 14, color: VeriaColors.textSecondary),
      hintStyle: GoogleFonts.inter(fontSize: 14, color: VeriaColors.textDisabled),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),

    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: VeriaColors.primary,
      unselectedItemColor: VeriaColors.textSecondary,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600),
      unselectedLabelStyle: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w400),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorColor: VeriaColors.primary,
      labelColor: VeriaColors.primary,
      unselectedLabelColor: VeriaColors.textSecondary,
      indicatorSize: TabBarIndicatorSize.tab,
      labelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
      unselectedLabelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400),
      dividerColor: VeriaColors.border,
    ),

    chipTheme: ChipThemeData(
      backgroundColor: Colors.transparent,
      side: const BorderSide(color: VeriaColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      labelStyle: GoogleFonts.inter(fontSize: 13, color: VeriaColors.textPrimary),
      selectedColor: VeriaColors.primary.withValues(alpha: 0.12),
      checkmarkColor: VeriaColors.primary,
    ),

    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: VeriaColors.border, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),
    dividerTheme: const DividerThemeData(
      color: VeriaColors.border,
      thickness: 1,
      space: 1,
    ),
  );
}

class VeriaTheme {
  VeriaTheme._();
  static ThemeData get lightTheme => buildVeriaTheme();
}
