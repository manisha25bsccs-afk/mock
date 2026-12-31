import 'package:material_ui/material_ui.dart';

/// Core color palette and semantic tokens for GroomGo.
abstract final class AppColors {
  // Brand & Neutrals
  static const Color charcoal = Color(0xFF1C1917);
  static const Color charcoalElevated = Color(0xFF262220);
  static const Color charcoalCard = Color(0xFF2C2724);
  static const Color charcoalMuted = Color(0xFF3A3430);

  static const Color cream = Color(0xFFFAF7F2);
  static const Color creamSurface = Color(0xFFF3EFE7);
  static const Color creamCard = Color(0xFFFFFFFF);
  static const Color creamBorder = Color(0xFFE5DFD3);

  // Brass / Champagne Gold Accent
  static const Color brass = Color(0xFFC28E36);
  static const Color brassLight = Color(0xFFDFB76C);
  static const Color brassDark = Color(0xFF966B20);
  static const Color brassTintLight = Color(0xFFF5EBDA);
  static const Color brassTintDark = Color(0xFF3D3120);

  // Semantic Status
  static const Color success = Color(0xFF1E7E5A);
  static const Color successTintLight = Color(0xFFE4F4EE);
  static const Color successTintDark = Color(0xFF163228);

  static const Color warning = Color(0xFFB4690E);
  static const Color warningTintLight = Color(0xFFFCF0DF);
  static const Color warningTintDark = Color(0xFF382816);

  static const Color error = Color(0xFFB9382C);
  static const Color errorTintLight = Color(0xFFFAE6E4);
  static const Color errorTintDark = Color(0xFF3A1E1B);

  static const Color info = Color(0xFF2B5B84);
  static const Color infoTintLight = Color(0xFFE5EEF6);
  static const Color infoTintDark = Color(0xFF1A2D3D);

  // Text
  static const Color textPrimaryLight = Color(0xFF1C1917);
  static const Color textSecondaryLight = Color(0xFF57534E);
  static const Color textMutedLight = Color(0xFF78716C);

  static const Color textPrimaryDark = Color(0xFFFAF7F2);
  static const Color textSecondaryDark = Color(0xFFD6D3D1);
  static const Color textMutedDark = Color(0xFFA8A29E);

  // Borders
  static const Color borderLight = creamBorder;
  static const Color borderDark = Color(0xFF3F3935);

  // Editorial gradients
  static const LinearGradient heroGradientLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1C1917), Color(0xFF352C23)],
  );

  static const LinearGradient heroGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A2D1A), Color(0xFF241E19)],
  );

  static const LinearGradient brassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD4A44C), Color(0xFFB07E28)],
  );
}

/// Custom semantic colors exposed via `Theme.of(context).extension<GroomGoColors>()`.
@immutable
class GroomGoColors extends ThemeExtension<GroomGoColors> {
  const GroomGoColors({
    required this.surfaceMuted,
    required this.cardSurface,
    required this.border,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentTint,
    required this.onAccent,
    required this.success,
    required this.successTint,
    required this.warning,
    required this.warningTint,
    required this.error,
    required this.errorTint,
    required this.info,
    required this.infoTint,
    required this.heroGradient,
    required this.webBackdrop,
  });

  final Color surfaceMuted;
  final Color cardSurface;
  final Color border;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentTint;
  final Color onAccent;
  final Color success;
  final Color successTint;
  final Color warning;
  final Color warningTint;
  final Color error;
  final Color errorTint;
  final Color info;
  final Color infoTint;
  final LinearGradient heroGradient;
  final Color webBackdrop;

  static const GroomGoColors light = GroomGoColors(
    surfaceMuted: AppColors.creamSurface,
    cardSurface: AppColors.creamCard,
    border: AppColors.borderLight,
    textSecondary: AppColors.textSecondaryLight,
    textMuted: AppColors.textMutedLight,
    accent: AppColors.brass,
    accentTint: AppColors.brassTintLight,
    onAccent: AppColors.charcoal,
    success: AppColors.success,
    successTint: AppColors.successTintLight,
    warning: AppColors.warning,
    warningTint: AppColors.warningTintLight,
    error: AppColors.error,
    errorTint: AppColors.errorTintLight,
    info: AppColors.info,
    infoTint: AppColors.infoTintLight,
    heroGradient: AppColors.heroGradientLight,
    webBackdrop: Color(0xFFECE6DA),
  );

  static const GroomGoColors dark = GroomGoColors(
    surfaceMuted: AppColors.charcoalElevated,
    cardSurface: AppColors.charcoalCard,
    border: AppColors.borderDark,
    textSecondary: AppColors.textSecondaryDark,
    textMuted: AppColors.textMutedDark,
    accent: AppColors.brassLight,
    accentTint: AppColors.brassTintDark,
    onAccent: AppColors.charcoal,
    success: Color(0xFF4CC393),
    successTint: AppColors.successTintDark,
    warning: Color(0xFFF0B25A),
    warningTint: AppColors.warningTintDark,
    error: Color(0xFFF08074),
    errorTint: AppColors.errorTintDark,
    info: Color(0xFF7CB4E2),
    infoTint: AppColors.infoTintDark,
    heroGradient: AppColors.heroGradientDark,
    webBackdrop: Color(0xFF141210),
  );

  @override
  GroomGoColors copyWith({
    Color? surfaceMuted,
    Color? cardSurface,
    Color? border,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentTint,
    Color? onAccent,
    Color? success,
    Color? successTint,
    Color? warning,
    Color? warningTint,
    Color? error,
    Color? errorTint,
    Color? info,
    Color? infoTint,
    LinearGradient? heroGradient,
    Color? webBackdrop,
  }) {
    return GroomGoColors(
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      cardSurface: cardSurface ?? this.cardSurface,
      border: border ?? this.border,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentTint: accentTint ?? this.accentTint,
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      successTint: successTint ?? this.successTint,
      warning: warning ?? this.warning,
      warningTint: warningTint ?? this.warningTint,
      error: error ?? this.error,
      errorTint: errorTint ?? this.errorTint,
      info: info ?? this.info,
      infoTint: infoTint ?? this.infoTint,
      heroGradient: heroGradient ?? this.heroGradient,
      webBackdrop: webBackdrop ?? this.webBackdrop,
    );
  }

  @override
  GroomGoColors lerp(ThemeExtension<GroomGoColors>? other, double t) {
    if (other is! GroomGoColors) return this;
    return GroomGoColors(
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      border: Color.lerp(border, other.border, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentTint: Color.lerp(accentTint, other.accentTint, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      successTint: Color.lerp(successTint, other.successTint, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningTint: Color.lerp(warningTint, other.warningTint, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoTint: Color.lerp(infoTint, other.infoTint, t)!,
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
      webBackdrop: Color.lerp(webBackdrop, other.webBackdrop, t)!,
    );
  }
}

/// Convenient BuildContext accessors for GroomGo theme tokens.
extension GroomGoThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  GroomGoColors get groomColors =>
      Theme.of(this).extension<GroomGoColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? GroomGoColors.dark
          : GroomGoColors.light);
}
