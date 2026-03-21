import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.amber,
        primary: AppColors.amber,
        onPrimary: AppColors.dark,
        secondary: AppColors.amberDim,
        background: AppColors.canvas,
        surface: AppColors.white,
        onSurface: AppColors.textPrimary,
      ),
      scaffoldBackgroundColor: AppColors.canvas,
      textTheme: GoogleFonts.dmSansTextTheme().copyWith(
        displayLarge: GoogleFonts.syne(fontWeight: FontWeight.w800),
        displayMedium: GoogleFonts.syne(fontWeight: FontWeight.w700),
        displaySmall: GoogleFonts.syne(fontWeight: FontWeight.w700),
        headlineLarge: GoogleFonts.syne(fontWeight: FontWeight.w700),
        headlineMedium: GoogleFonts.syne(fontWeight: FontWeight.w600),
        headlineSmall: GoogleFonts.syne(fontWeight: FontWeight.w600),
        titleLarge: GoogleFonts.syne(fontWeight: FontWeight.w600, fontSize: 18),
        titleMedium: GoogleFonts.syne(fontWeight: FontWeight.w600, fontSize: 16),
        titleSmall: GoogleFonts.syne(fontWeight: FontWeight.w600, fontSize: 14),
        bodyLarge: GoogleFonts.dmSans(fontSize: 16),
        bodyMedium: GoogleFonts.dmSans(fontSize: 14),
        bodySmall: GoogleFonts.dmSans(fontSize: 12),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        shadowColor: Colors.black.withOpacity(0.06),
        titleTextStyle: GoogleFonts.syne(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border, width: 0.8),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.canvas,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border, width: 0.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.amber, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.danger, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        labelStyle: GoogleFonts.dmSans(color: AppColors.textSecondary, fontSize: 14),
        floatingLabelStyle: GoogleFonts.dmSans(color: AppColors.amber, fontSize: 12),
        hintStyle: GoogleFonts.dmSans(color: AppColors.textTertiary, fontSize: 14),
        errorStyle: GoogleFonts.dmSans(color: AppColors.danger, fontSize: 11),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.amber,
          foregroundColor: AppColors.dark,
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          minimumSize: const Size(0, 52),
          textStyle: GoogleFonts.syne(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.amber.withOpacity(0.15),
        iconTheme: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return const IconThemeData(color: AppColors.amber, size: 22);
          }
          return const IconThemeData(color: AppColors.textTertiary, size: 22);
        }),
        labelTextStyle: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.amber,
            );
          }
          return GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: AppColors.textTertiary,
          );
        }),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        height: 64,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) return AppColors.amber;
          return Colors.transparent;
        }),
        checkColor: MaterialStateProperty.all(AppColors.dark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 0.5,
        space: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        contentTextStyle: GoogleFonts.dmSans(fontSize: 13),
      ),
      dialogTheme: DialogTheme(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        backgroundColor: AppColors.white,
        titleTextStyle: GoogleFonts.syne(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        contentTextStyle: GoogleFonts.dmSans(
          fontSize: 14,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  static ThemeData get dark {
    return ThemeData.dark(useMaterial3: true).copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.amber,
        brightness: Brightness.dark,
        primary: AppColors.amber,
        onPrimary: AppColors.dark,
        secondary: AppColors.amberDim,
        surface: const Color(0xFF181817),
        onSurface: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.dark,
      textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.syne(fontWeight: FontWeight.w800, color: Colors.white),
        displayMedium: GoogleFonts.syne(fontWeight: FontWeight.w700, color: Colors.white),
        titleLarge: GoogleFonts.syne(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
        titleMedium: GoogleFonts.syne(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.white),
        titleSmall: GoogleFonts.syne(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: GoogleFonts.syne(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
      ),
      cardTheme: CardTheme(
        color: const Color(0xFF181817),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.white.withOpacity(0.07), width: 0.8),
        ),
        margin: EdgeInsets.zero,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) return AppColors.amber;
          return Colors.transparent;
        }),
        checkColor: MaterialStateProperty.all(AppColors.dark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: BorderSide(color: Colors.white.withOpacity(0.2), width: 1.5),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0F0F0E),
        indicatorColor: AppColors.amber.withOpacity(0.15),
        iconTheme: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return const IconThemeData(color: AppColors.amber, size: 22);
          }
          return const IconThemeData(color: Colors.white38, size: 22);
        }),
        labelTextStyle: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.amber);
          }
          return GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w400, color: Colors.white38);
        }),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 0,
        height: 64,
      ),
      dividerTheme: DividerThemeData(
        color: Colors.white.withOpacity(0.07),
        thickness: 0.5,
        space: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        contentTextStyle: GoogleFonts.dmSans(fontSize: 13),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: const Color(0xFF181817),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        titleTextStyle: GoogleFonts.syne(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
        contentTextStyle: GoogleFonts.dmSans(fontSize: 14, color: Colors.white60),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1), width: 0.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1), width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.amber, width: 1.5),
        ),
        labelStyle: GoogleFonts.dmSans(color: Colors.white38, fontSize: 14),
        floatingLabelStyle: GoogleFonts.dmSans(color: AppColors.amber, fontSize: 12),
        hintStyle: GoogleFonts.dmSans(color: Colors.white24, fontSize: 14),
        errorStyle: GoogleFonts.dmSans(color: AppColors.danger, fontSize: 11),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.amber,
          foregroundColor: AppColors.dark,
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
      ),
    );
  }
}
