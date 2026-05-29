import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ── Brand Palette ─────────────────────────────────────────────────────────
  static const Color darkBlack   = Color(0xFF091413);
  static const Color deepGreen   = Color(0xFF285A48);
  static const Color mediumGreen = Color(0xFF408A71);
  static const Color lightMint   = Color(0xFFB0E4CC);

  // ── Semantic: Dark theme surfaces ─────────────────────────────────────────
  static const Color darkSurface  = Color(0xFF0F1C19); // slightly green-tinted card bg
  static const Color darkCard     = Color(0xFF162620); // elevated card
  static const Color darkBorder   = Color(0xFF1E3830); // subtle dividers

  // ── Semantic: Light theme surfaces ────────────────────────────────────────
  static const Color lightSurface = Color(0xFFF3FAF6);
  static const Color lightCard    = Color(0xFFE8F5EE);
  static const Color lightBorder  = Color(0xFFCCE9DA);

  // ── Status colors ─────────────────────────────────────────────────────────
  static const Color priceUp   = Color(0xFF16C784); // green  – price increase
  static const Color priceDown = Color(0xFFEA3943); // red    – price decrease
  static const Color accent    = Color(0xFF408A71); // teal   – interactive accent

  // ── Text hierarchy ────────────────────────────────────────────────────────
  // Dark theme
  static const Color darkTextPrimary = Color(0xFFB0E4CC);   // lightMint
  static const Color darkTextSecond  = Color(0xFF7AB89C);   // muted mint
  static const Color darkTextMuted   = Color(0xFF3D6657);   // very muted

  // Light theme
  static const Color lightTextPrimary = Color(0xFF091413);  // darkBlack
  static const Color lightTextSecond  = Color(0xFF285A48);  // deepGreen
  static const Color lightTextMuted   = Color(0xFF7AB89C);  // muted
}

// ─────────────────────────────────────────────────────────────────────────────
// THEME EXTENSION  –  lets any widget do Theme.of(ctx).ext<AppColorExt>()
// ─────────────────────────────────────────────────────────────────────────────
class AppColorExt extends ThemeExtension<AppColorExt> {
  final Color surface;
  final Color card;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color priceUp;
  final Color priceDown;
  final Color accent;

  const AppColorExt({
    required this.surface,
    required this.card,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.priceUp,
    required this.priceDown,
    required this.accent,
  });

  @override
  AppColorExt copyWith({
    Color? surface, Color? card, Color? border,
    Color? textPrimary, Color? textSecondary, Color? textMuted,
    Color? priceUp, Color? priceDown, Color? accent,
  }) => AppColorExt(
    surface:       surface       ?? this.surface,
    card:          card          ?? this.card,
    border:        border        ?? this.border,
    textPrimary:   textPrimary   ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textMuted:     textMuted     ?? this.textMuted,
    priceUp:       priceUp       ?? this.priceUp,
    priceDown:     priceDown     ?? this.priceDown,
    accent:        accent        ?? this.accent,
  );

  @override
  AppColorExt lerp(AppColorExt? other, double t) {
    if (other == null) return this;
    return AppColorExt(
      surface:       Color.lerp(surface,       other.surface,       t)!,
      card:          Color.lerp(card,           other.card,           t)!,
      border:        Color.lerp(border,         other.border,         t)!,
      textPrimary:   Color.lerp(textPrimary,    other.textPrimary,    t)!,
      textSecondary: Color.lerp(textSecondary,  other.textSecondary,  t)!,
      textMuted:     Color.lerp(textMuted,      other.textMuted,      t)!,
      priceUp:       Color.lerp(priceUp,        other.priceUp,        t)!,
      priceDown:     Color.lerp(priceDown,      other.priceDown,      t)!,
      accent:        Color.lerp(accent,         other.accent,         t)!,
    );
  }

  // ── Presets ───────────────────────────────────────────────────────────────
  static const dark = AppColorExt(
    surface:       AppColors.darkSurface,
    card:          AppColors.darkCard,
    border:        AppColors.darkBorder,
    textPrimary:   AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecond,
    textMuted:     AppColors.darkTextMuted,
    priceUp:       AppColors.priceUp,
    priceDown:     AppColors.priceDown,
    accent:        AppColors.accent,
  );

  static const light = AppColorExt(
    surface:       AppColors.lightSurface,
    card:          AppColors.lightCard,
    border:        AppColors.lightBorder,
    textPrimary:   AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecond,
    textMuted:     AppColors.lightTextMuted,
    priceUp:       AppColors.priceUp,
    priceDown:     AppColors.priceDown,
    accent:        AppColors.accent,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// CONVENIENCE EXTENSION  –  Theme.of(ctx).appColors
// ─────────────────────────────────────────────────────────────────────────────
extension AppThemeX on ThemeData {
  AppColorExt get appColors => extension<AppColorExt>() ?? AppColorExt.dark;
}

// ─────────────────────────────────────────────────────────────────────────────
// TEXT THEME HELPER  –  Google Sans via google_fonts
// ─────────────────────────────────────────────────────────────────────────────
TextTheme _googleSansTextTheme(TextTheme base, Color primary, Color secondary) {
  // Google Sans is exposed as "Nunito Sans" in google_fonts — closest match.
  // If you have the actual Google Sans .ttf assets, swap to fontFamily: 'GoogleSans'.
  final gs = GoogleFonts.nunitoSansTextTheme(base);
  return gs.copyWith(
    displayLarge:  gs.displayLarge?.copyWith(color: primary,   fontWeight: FontWeight.w800),
    displayMedium: gs.displayMedium?.copyWith(color: primary,  fontWeight: FontWeight.w700),
    headlineLarge: gs.headlineLarge?.copyWith(color: primary,  fontWeight: FontWeight.w700),
    headlineMedium:gs.headlineMedium?.copyWith(color: primary, fontWeight: FontWeight.w700),
    titleLarge:    gs.titleLarge?.copyWith(color: primary,     fontWeight: FontWeight.w600),
    titleMedium:   gs.titleMedium?.copyWith(color: primary,    fontWeight: FontWeight.w600),
    titleSmall:    gs.titleSmall?.copyWith(color: secondary,   fontWeight: FontWeight.w500),
    bodyLarge:     gs.bodyLarge?.copyWith(color: primary),
    bodyMedium:    gs.bodyMedium?.copyWith(color: secondary),
    bodySmall:     gs.bodySmall?.copyWith(color: secondary),
    labelLarge:    gs.labelLarge?.copyWith(color: primary,     fontWeight: FontWeight.w600),
    labelMedium:   gs.labelMedium?.copyWith(color: secondary),
    labelSmall:    gs.labelSmall?.copyWith(color: secondary),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// APP THEME
// ─────────────────────────────────────────────────────────────────────────────
class AppTheme {
  // ── LIGHT THEME ───────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor:  AppColors.deepGreen,
        primary:    AppColors.deepGreen,
        secondary:  AppColors.mediumGreen,
        surface:    Colors.white,
        onSurface:  AppColors.darkBlack,
      ),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.darkBlack,
        elevation: 0,
        titleTextStyle: GoogleFonts.nunitoSans(
          color: AppColors.darkBlack,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: _googleSansTextTheme(
        base.textTheme,
        AppColors.lightTextPrimary,
        AppColors.lightTextSecond,
      ),
      dividerColor: AppColors.lightBorder,
      cardColor: AppColors.lightCard,
      extensions: const [AppColorExt.light],
    );
  }

  // ── DARK THEME ────────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor:  AppColors.lightMint,
        brightness: Brightness.dark,
        primary:    AppColors.lightMint,
        secondary:  AppColors.mediumGreen,
        surface:    AppColors.darkBlack,
        onSurface:  AppColors.lightMint,
      ),
      scaffoldBackgroundColor: AppColors.darkBlack,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBlack,
        foregroundColor: AppColors.lightMint,
        elevation: 0,
        titleTextStyle: GoogleFonts.nunitoSans(
          color: AppColors.lightMint,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: _googleSansTextTheme(
        base.textTheme,
        AppColors.darkTextPrimary,
        AppColors.darkTextSecond,
      ),
      dividerColor: AppColors.darkBorder,
      cardColor: AppColors.darkCard,
      extensions: const [AppColorExt.dark],
    );
  }
}