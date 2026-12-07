// app_theme.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // ============================================================
  // PREMIUM TRAVEL BRAND COLORS
  // ============================================================

  // Main backgrounds
  static const Color ivory = Color(0xFFF8F6F0);
  static const Color cream = Color(0xFFF1EDE3);
  static const Color white = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFFCFBF8);

  // Main brand colors
  static const Color navy = Color(0xFF173B43);
  static const Color charcoal = Color(0xFF243337);
  static const Color deepNavy = Color(0xFF0F2C34);

  // Secondary luxury colors
  static const Color gold = Color(0xFFC69A5B);
  static const Color softGold = Color(0xFFE8D7B8);
  static const Color champagne = Color(0xFFF3E7D0);

  // Natural travel colors
  static const Color sage = Color(0xFF6D8A7A);
  static const Color sageSoft = Color(0xFFE7EFEA);
  static const Color tealSoft = Color(0xFFE4EFED);
  static const Color tealDark = Color(0xFF12343A);

  // Neutral colors
  static const Color grey = Color(0xFF697679);
  static const Color greyDark = Color(0xFF465458);
  static const Color lightGrey = Color(0xFFE3E6E2);
  static const Color borderSoft = Color(0xFFE8E6DF);

  // Status colors
  static const Color successColor = Color(0xFF3D7B61);
  static const Color errorColor = Color(0xFFB74F4F);
  static const Color infoColor = Color(0xFF477E8B);
  static const Color warningColor = Color(0xFFC58A42);

  // ============================================================
  // BACKWARD COMPATIBILITY
  // ============================================================

  static const Color backgroundColor = ivory;
  static const Color primaryColor = navy;
  static const Color primarySoft = cream;
  static const Color error = errorColor;

  // ============================================================
  // TYPOGRAPHY
  // ============================================================

  // Large hero heading
  static TextStyle get displayLarge => GoogleFonts.playfairDisplay(
    fontSize: 58,
    fontWeight: FontWeight.w600,
    height: 1.03,
    letterSpacing: -1.8,
    color: charcoal,
  );

  // Section heading
  static TextStyle get displayMedium => GoogleFonts.playfairDisplay(
    fontSize: 46,
    fontWeight: FontWeight.w600,
    height: 1.07,
    letterSpacing: -1.25,
    color: charcoal,
  );

  static TextStyle get displaySmall => GoogleFonts.playfairDisplay(
    fontSize: 36,
    fontWeight: FontWeight.w600,
    height: 1.10,
    letterSpacing: -0.7,
    color: charcoal,
  );

  static TextStyle get heading1 => GoogleFonts.playfairDisplay(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 1.12,
    letterSpacing: -0.45,
    color: charcoal,
  );

  static TextStyle get heading2 => GoogleFonts.playfairDisplay(
    fontSize: 26,
    fontWeight: FontWeight.w600,
    height: 1.18,
    letterSpacing: -0.2,
    color: charcoal,
  );

  static TextStyle get heading3 => GoogleFonts.playfairDisplay(
    fontSize: 21,
    fontWeight: FontWeight.w600,
    height: 1.24,
    color: charcoal,
  );

  // Main body
  static TextStyle get bodyLarge => GoogleFonts.manrope(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.65,
    color: charcoal,
  );

  static TextStyle get bodyMedium => GoogleFonts.manrope(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.55,
    color: grey,
  );

  static TextStyle get bodySmall => GoogleFonts.manrope(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: grey,
  );

  // Labels
  static TextStyle get labelLarge => GoogleFonts.manrope(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.15,
    color: charcoal,
  );

  // Navigation
  static TextStyle get navText => GoogleFonts.manrope(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.05,
    color: charcoal,
  );

  // Buttons
  static TextStyle get buttonText => GoogleFonts.manrope(
    fontSize: 13,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.25,
    color: white,
  );

  // Small uppercase style
  static TextStyle get overline => GoogleFonts.manrope(
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.6,
    color: gold,
  );

  // ============================================================
  // LIGHT THEME
  // ============================================================

  static ThemeData get lightTheme {
    final baseTheme = ThemeData.light(
      useMaterial3: true,
    );

    return baseTheme.copyWith(
      // ========================================================
      // GLOBAL
      // ========================================================

      scaffoldBackgroundColor: ivory,

      colorScheme: const ColorScheme.light(
        primary: navy,
        secondary: gold,
        surface: white,
        error: errorColor,
        onPrimary: white,
        onSecondary: charcoal,
        onSurface: charcoal,
        onError: white,
      ),

      splashColor: gold.withValues(alpha: 0.08),
      highlightColor: gold.withValues(alpha: 0.04),

      // ========================================================
      // APP BAR
      // ========================================================

      appBarTheme: AppBarTheme(
        backgroundColor: white,
        foregroundColor: charcoal,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        toolbarHeight: 72,
        titleTextStyle: GoogleFonts.playfairDisplay(
          fontSize: 25,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.35,
          color: charcoal,
        ),
        iconTheme: const IconThemeData(
          color: charcoal,
          size: 22,
        ),
      ),

      // ========================================================
      // TEXT THEME
      // ========================================================

      textTheme: TextTheme(
        displayLarge: displayLarge,
        displayMedium: displayMedium,
        displaySmall: displaySmall,
        headlineLarge: heading1,
        headlineMedium: heading2,
        headlineSmall: heading3,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: labelLarge,
      ),

      // ========================================================
      // ELEVATED BUTTON
      // ========================================================

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          foregroundColor: white,
          disabledBackgroundColor: lightGrey,
          disabledForegroundColor: grey,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(150, 50),
          padding: const EdgeInsets.symmetric(
            horizontal: 25,
            vertical: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.25,
          ),
        ),
      ),

      // ========================================================
      // OUTLINED BUTTON
      // ========================================================

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: navy,
          backgroundColor: Colors.transparent,
          minimumSize: const Size(150, 50),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ),
          side: const BorderSide(
            color: navy,
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),

      // ========================================================
      // TEXT BUTTON
      // ========================================================

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: navy,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),

      // ========================================================
      // INPUT FIELDS
      // ========================================================

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),

        hintStyle: GoogleFonts.manrope(
          fontSize: 13,
          color: grey,
          fontWeight: FontWeight.w400,
        ),

        labelStyle: GoogleFonts.manrope(
          fontSize: 13,
          color: grey,
        ),

        floatingLabelStyle: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: navy,
        ),

        prefixIconColor: grey,
        suffixIconColor: grey,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: borderSoft,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: borderSoft,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: navy,
            width: 1.4,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: errorColor,
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: errorColor,
            width: 1.4,
          ),
        ),
      ),

      // ========================================================
      // CARD
      // ========================================================

      cardTheme: CardThemeData(
        color: white,
        elevation: 0,
        shadowColor: Colors.black12,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(
            color: borderSoft,
            width: 0.8,
          ),
        ),
      ),

      // ========================================================
      // DIVIDER
      // ========================================================

      dividerTheme: const DividerThemeData(
        color: borderSoft,
        thickness: 0.8,
        space: 1,
      ),

      // ========================================================
      // CHIP
      // ========================================================

      chipTheme: ChipThemeData(
        backgroundColor: cream,
        selectedColor: navy,
        disabledColor: lightGrey,

        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 8,
        ),

        labelStyle: GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: charcoal,
        ),

        secondaryLabelStyle: GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: white,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),

        side: BorderSide.none,
      ),

      // ========================================================
      // ICON
      // ========================================================

      iconTheme: const IconThemeData(
        color: charcoal,
        size: 21,
      ),

      // ========================================================
      // NAVIGATION BAR
      // ========================================================

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: white,
        elevation: 0,
        height: 72,

        indicatorColor: sageSoft,

        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.manrope(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: charcoal,
          ),
        ),

        iconTheme: const WidgetStatePropertyAll(
          IconThemeData(
            size: 21,
            color: charcoal,
          ),
        ),
      ),

      // ========================================================
      // SNACK BAR
      // ========================================================

      snackBarTheme: SnackBarThemeData(
        backgroundColor: navy,
        elevation: 6,
        behavior: SnackBarBehavior.floating,

        contentTextStyle: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: white,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // ========================================================
      // PROGRESS INDICATOR
      // ========================================================

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: gold,
        linearTrackColor: cream,
      ),

      // ========================================================
      // CHECKBOX
      // ========================================================

      checkboxTheme: CheckboxThemeData(
        side: const BorderSide(
          color: lightGrey,
          width: 1.2,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),

        fillColor: WidgetStateProperty.resolveWith<Color?>(
              (states) {
            if (states.contains(WidgetState.selected)) {
              return navy;
            }

            return white;
          },
        ),
      ),

      // ========================================================
      // SWITCH
      // ========================================================

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
              (states) {
            if (states.contains(WidgetState.selected)) {
              return white;
            }

            return grey;
          },
        ),

        trackColor: WidgetStateProperty.resolveWith<Color?>(
              (states) {
            if (states.contains(WidgetState.selected)) {
              return navy;
            }

            return lightGrey;
          },
        ),
      ),

      // ========================================================
      // TOOLTIP
      // ========================================================

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: navy,
          borderRadius: BorderRadius.circular(9),
        ),

        textStyle: GoogleFonts.manrope(
          fontSize: 12,
          color: white,
        ),
      ),

      // ========================================================
      // DIALOG
      // ========================================================

      dialogTheme: DialogThemeData(
        backgroundColor: white,
        surfaceTintColor: Colors.transparent,
        elevation: 12,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),

        titleTextStyle: GoogleFonts.playfairDisplay(
          fontSize: 25,
          fontWeight: FontWeight.w600,
          color: charcoal,
        ),

        contentTextStyle: GoogleFonts.manrope(
          fontSize: 14,
          height: 1.55,
          color: grey,
        ),
      ),

      // ========================================================
      // BOTTOM SHEET
      // ========================================================

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: white,
        surfaceTintColor: Colors.transparent,
        elevation: 10,
        showDragHandle: true,
      ),
    );
  }

  // ============================================================
  // COMMON DESIGN HELPERS
  // ============================================================

  /// Premium white card
  static BoxDecoration luxuryCard({
    Color color = white,
    double radius = 18,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderSoft,
        width: 0.8,
      ),
      boxShadow: softShadow,
    );
  }

  /// Image overlay for travel cards / hero sections.
  static BoxDecoration imageOverlay() {
    return const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [
          0.20,
          0.62,
          1.0,
        ],
        colors: [
          Colors.transparent,
          Color(0x33000000),
          Color(0xC9000000),
        ],
      ),
    );
  }

  /// Premium dark accent section.
  static BoxDecoration navySection() {
    return const BoxDecoration(
      color: navy,
    );
  }

  /// Gold outlined element.
  static BoxDecoration goldBorder() {
    return BoxDecoration(
      border: Border.all(
        color: gold,
        width: 1,
      ),
      borderRadius: BorderRadius.circular(12),
    );
  }

  /// Soft neutral surface.
  static BoxDecoration softSurface({
    double radius = 18,
  }) {
    return BoxDecoration(
      color: surfaceSoft,
      borderRadius: BorderRadius.circular(radius),
    );
  }

  /// Light champagne surface.
  static BoxDecoration champagneSurface({
    double radius = 18,
  }) {
    return BoxDecoration(
      color: champagne,
      borderRadius: BorderRadius.circular(radius),
    );
  }

  /// Soft sage surface.
  static BoxDecoration sageSurface({
    double radius = 18,
  }) {
    return BoxDecoration(
      color: sageSoft,
      borderRadius: BorderRadius.circular(radius),
    );
  }

  /// Very light border.
  static BoxDecoration subtleBorder({
    double radius = 14,
  }) {
    return BoxDecoration(
      color: white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderSoft,
        width: 1,
      ),
    );
  }

  // ============================================================
  // SHADOWS
  // ============================================================

  static List<BoxShadow> get softShadow {
    return const [
      BoxShadow(
        color: Color(0x0A172124),
        blurRadius: 28,
        offset: Offset(0, 10),
      ),
    ];
  }

  static List<BoxShadow> get cardShadow {
    return const [
      BoxShadow(
        color: Color(0x0D172124),
        blurRadius: 22,
        offset: Offset(0, 8),
      ),
    ];
  }

  static List<BoxShadow> get floatingShadow {
    return const [
      BoxShadow(
        color: Color(0x14172A2E),
        blurRadius: 35,
        offset: Offset(0, 15),
      ),
    ];
  }
}