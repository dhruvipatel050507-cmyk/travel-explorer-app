// responsive.dart

import 'package:flutter/material.dart';

class Responsive {
  Responsive._();

  // ============================================================
  // BREAKPOINTS
  // ============================================================

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;
  static const double largeDesktopBreakpoint = 1440;

  // ============================================================
  // DEVICE CHECKS
  // ============================================================

  static bool isMobile(BuildContext context) {
    return width(context) < mobileBreakpoint;
  }

  static bool isTablet(BuildContext context) {
    final screenWidth = width(context);

    return screenWidth >= mobileBreakpoint &&
        screenWidth < desktopBreakpoint;
  }

  static bool isDesktop(BuildContext context) {
    return width(context) >= desktopBreakpoint;
  }

  static bool isTabletOrDesktop(BuildContext context) {
    return width(context) >= mobileBreakpoint;
  }

  // ============================================================
  // SCREEN DIMENSIONS
  // ============================================================

  static double width(BuildContext context) {
    return MediaQuery.sizeOf(context).width;
  }

  static double height(BuildContext context) {
    return MediaQuery.sizeOf(context).height;
  }

  // ============================================================
  // CONTENT WIDTH
  // ============================================================

  static double contentMaxWidth(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= largeDesktopBreakpoint) {
      return 1360;
    }

    if (screenWidth >= desktopBreakpoint) {
      return 1200;
    }

    if (screenWidth >= tabletBreakpoint) {
      return 920;
    }

    return screenWidth - 40;
  }

  // ============================================================
  // HORIZONTAL PADDING
  // ============================================================

  static double horizontalPadding(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= largeDesktopBreakpoint) {
      return 64;
    }

    if (screenWidth >= desktopBreakpoint) {
      return 48;
    }

    if (screenWidth >= tabletBreakpoint) {
      return 36;
    }

    if (screenWidth >= mobileBreakpoint) {
      return 28;
    }

    return 20;
  }

  // ============================================================
  // RESPONSIVE VALUE
  // ============================================================

  static T value<T>(
      BuildContext context, {
        required T mobile,
        T? tablet,
        T? desktop,
      }) {
    if (isDesktop(context)) {
      return desktop ?? tablet ?? mobile;
    }

    if (isTablet(context)) {
      return tablet ?? mobile;
    }

    return mobile;
  }

  // ============================================================
  // RESPONSIVE FONT SIZE
  // ============================================================

  static double fontSize(
      BuildContext context, {
        required double mobile,
        double? tablet,
        double? desktop,
      }) {
    return value<double>(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }

  // ============================================================
  // RESPONSIVE SPACING
  // ============================================================

  static double spacing(
      BuildContext context, {
        required double mobile,
        double? tablet,
        double? desktop,
      }) {
    return value<double>(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }

  // ============================================================
  // SECTION SPACING
  // ============================================================

  static double sectionSpacing(BuildContext context) {
    return value<double>(
      context,
      mobile: 52,
      tablet: 68,
      desktop: 88,
    );
  }

  // ============================================================
  // GRID COLUMNS
  // ============================================================

  static int gridColumns(
      BuildContext context, {
        int mobile = 1,
        int tablet = 2,
        int desktop = 3,
      }) {
    if (isDesktop(context)) {
      return desktop;
    }

    if (isTablet(context)) {
      return tablet;
    }

    return mobile;
  }

  // ============================================================
  // CARD WIDTH
  // ============================================================

  static double cardWidth(
      BuildContext context, {
        double mobile = double.infinity,
        double? tablet,
        double? desktop,
      }) {
    final screenWidth = width(context);

    if (isDesktop(context)) {
      return desktop ??
          ((screenWidth -
              (horizontalPadding(context) * 2) -
              48) /
              3);
    }

    if (isTablet(context)) {
      return tablet ??
          ((screenWidth -
              (horizontalPadding(context) * 2) -
              24) /
              2);
    }

    return mobile;
  }

  // ============================================================
  // HERO HEIGHT
  // ============================================================

  static double heroHeight(
      BuildContext context, {
        double mobile = 500,
        double tablet = 540,
        double desktop = 620,
      }) {
    if (isDesktop(context)) {
      return desktop;
    }

    if (isTablet(context)) {
      return tablet;
    }

    return mobile;
  }

  // ============================================================
  // NAVIGATION HEIGHT
  // ============================================================

  static double navigationHeight(BuildContext context) {
    if (isMobile(context)) {
      return 70;
    }

    if (isTablet(context)) {
      return 76;
    }

    return 82;
  }

  // ============================================================
  // CONTENT CONSTRAINT
  // ============================================================

  static Widget constrained(
      BuildContext context, {
        required Widget child,
        double? maxWidth,
      }) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? contentMaxWidth(context),
        ),
        child: child,
      ),
    );
  }

  // ============================================================
  // RESPONSIVE PAGE PADDING
  // ============================================================

  static EdgeInsets pagePadding(BuildContext context) {
    return EdgeInsets.symmetric(
      horizontal: horizontalPadding(context),
      vertical: value<double>(
        context,
        mobile: 24,
        tablet: 34,
        desktop: 46,
      ),
    );
  }

  // ============================================================
  // RESPONSIVE BORDER RADIUS
  // ============================================================

  static double borderRadius(
      BuildContext context, {
        double mobile = 14,
        double desktop = 20,
      }) {
    return isMobile(context) ? mobile : desktop;
  }

  // ============================================================
  // IMAGE HEIGHT
  // ============================================================

  static double imageHeight(
      BuildContext context, {
        double mobile = 220,
        double tablet = 240,
        double desktop = 280,
      }) {
    return value<double>(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }

  // ============================================================
  // CONTENT SIDE SPACING
  // ============================================================

  static double contentGap(BuildContext context) {
    return value<double>(
      context,
      mobile: 16,
      tablet: 22,
      desktop: 30,
    );
  }
}