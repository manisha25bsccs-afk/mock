import 'package:material_ui/material_ui.dart';

/// Spacing, radius, and sizing tokens for GroomGo.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;

  static const double pagePadding = lg;
  static const double maxMobileWidth = 480;
}

/// Corner radius tokens for consistent Material 3 geometry.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double pill = 999;

  static final BorderRadius card = BorderRadius.circular(lg);
  static final BorderRadius button = BorderRadius.circular(md);
  static final BorderRadius input = BorderRadius.circular(md);
  static final BorderRadius sheet = const BorderRadius.vertical(
    top: Radius.circular(xxl),
  );
  static final BorderRadius full = BorderRadius.circular(pill);
}

/// Icon sizing tokens.
abstract final class AppIconSizes {
  static const double xs = 14;
  static const double sm = 18;
  static const double md = 22;
  static const double lg = 26;
  static const double xl = 36;
}
