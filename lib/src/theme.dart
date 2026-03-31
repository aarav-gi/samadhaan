import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Brand Colors ────────────────────────────────────────────────────────────
class AppColors {
  AppColors._();

  static const primary = Color(0xFF6C47FF);
  static const primaryLight = Color(0xFF8B6BFF);
  static const primaryDark = Color(0xFF4F2FE8);
  static const primaryMuted = Color(0xFF6C47FF);

  static const secondary = Color(0xFFFF4D8F);
  static const secondaryLight = Color(0xFFFF6BA8);

  static const accent = Color(0xFF00D4FF);
  static const accentGreen = Color(0xFF00E5A0);

  static const gradientPrimary = [Color(0xFF6C47FF), Color(0xFF9B59FF)];
  static const gradientSecondary = [Color(0xFFFF4D8F), Color(0xFFFF8B6B)];
  static const gradientSuccess = [Color(0xFF00B09B), Color(0xFF96C93D)];
  static const gradientWarning = [Color(0xFFF7971E), Color(0xFFFFD200)];
  static const gradientInfo = [Color(0xFF4776E6), Color(0xFF8E54E9)];
  static const gradientHome = [Color(0xFF6C47FF), Color(0xFFFF4D8F)];
  static const gradientMaterials = [Color(0xFF1CB5E0), Color(0xFF000851)];
  static const gradientGroups = [Color(0xFF8E2DE2), Color(0xFF4A00E0)];
  static const gradientChat = [Color(0xFF11998E), Color(0xFF38EF7D)];
  static const gradientProfile = [Color(0xFFFC466B), Color(0xFF3F5EFB)];
  static const gradientMcq = [
    Color(0xFF1FA2FF),
    Color(0xFF12D8FA),
    Color(0xFFA6FFCB),
  ];
  static const gradientTest = [Color(0xFFF7971E), Color(0xFFFFD200)];
  static const gradientOnboarding = [
    Color(0xFF0F0C29),
    Color(0xFF302B63),
    Color(0xFF24243E),
  ];

  static const lightBg = Color(0xFFF5F7FF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightCardAlt = Color(0xFFF0F2FF);
  static const lightBorder = Color(0xFFE8ECFF);
  static const lightBorderStrong = Color(0xFFD0D5F7);

  static const darkBg = Color(0xFF0D0B1E);
  static const darkCard = Color(0xFF16133A);
  static const darkCardAlt = Color(0xFF1E1B4B);
  static const darkCardElevated = Color(0xFF232054);
  static const darkBorder = Color(0xFF2D2A5A);
  static const darkBorderStrong = Color(0xFF3D3A7A);

  static const textLight = Color(0xFF1A1440);
  static const textDark = Color(0xFFF0EFFF);
  static const textMuted = Color(0xFF8B8FAE);
  static const textMutedLight = Color(0xFFA0A4C0);

  static const success = Color(0xFF00B09B);
  static const successLight = Color(0xFF00E5A0);
  static const error = Color(0xFFFF4560);
  static const errorLight = Color(0xFFFF6B8A);
  static const warning = Color(0xFFF7971E);
  static const warningLight = Color(0xFFFFD200);
  static const info = Color(0xFF4776E6);
  static const infoLight = Color(0xFF8E54E9);
}

// ─── Spacing ──────────────────────────────────────────────────────────────────
class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
  static const xxxl = 64.0;
}

// ─── Border Radius ────────────────────────────────────────────────────────────
class AppRadius {
  AppRadius._();
  static const xs = 6.0;
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 40.0;
  static const pill = 100.0;
}

// ─── Shadows ──────────────────────────────────────────────────────────────────
class AppShadows {
  AppShadows._();

  static List<BoxShadow> soft(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.12),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: color.withValues(alpha: 0.06),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> card = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.02),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> cardDark = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.25),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> glow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.35),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: color.withValues(alpha: 0.15),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> glowStrong(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.5),
          blurRadius: 32,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> navBar = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, -4),
    ),
  ];
}

// ─── Durations ────────────────────────────────────────────────────────────────
class AppDuration {
  AppDuration._();
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 400);
  static const verySlow = Duration(milliseconds: 600);
}

// ─── Theme Builder ────────────────────────────────────────────────────────────
ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;

  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: brightness,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: isDark ? AppColors.darkCard : AppColors.lightCard,
    error: AppColors.error,
  ).copyWith(
    primaryContainer: isDark
        ? AppColors.primary.withValues(alpha: 0.2)
        : AppColors.primary.withValues(alpha: 0.1),
    secondaryContainer: isDark
        ? AppColors.secondary.withValues(alpha: 0.2)
        : AppColors.secondary.withValues(alpha: 0.1),
    surfaceContainerHighest:
        isDark ? AppColors.darkCardAlt : AppColors.lightCardAlt,
    onSurface: isDark ? AppColors.textDark : AppColors.textLight,
  );

  final baseTextTheme =
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;

  final textTheme =
      GoogleFonts.plusJakartaSansTextTheme(baseTextTheme).copyWith(
    displayLarge: GoogleFonts.plusJakartaSans(
      fontSize: 57,
      fontWeight: FontWeight.w800,
      color: isDark ? AppColors.textDark : AppColors.textLight,
      letterSpacing: -1.5,
    ),
    displayMedium: GoogleFonts.plusJakartaSans(
      fontSize: 45,
      fontWeight: FontWeight.w700,
      color: isDark ? AppColors.textDark : AppColors.textLight,
    ),
    headlineLarge: GoogleFonts.plusJakartaSans(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      color: isDark ? AppColors.textDark : AppColors.textLight,
      letterSpacing: -0.5,
    ),
    headlineMedium: GoogleFonts.plusJakartaSans(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: isDark ? AppColors.textDark : AppColors.textLight,
    ),
    headlineSmall: GoogleFonts.plusJakartaSans(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: isDark ? AppColors.textDark : AppColors.textLight,
    ),
    titleLarge: GoogleFonts.plusJakartaSans(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: isDark ? AppColors.textDark : AppColors.textLight,
    ),
    titleMedium: GoogleFonts.plusJakartaSans(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: isDark ? AppColors.textDark : AppColors.textLight,
    ),
    titleSmall: GoogleFonts.plusJakartaSans(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: isDark ? AppColors.textDark : AppColors.textLight,
    ),
    bodyLarge: GoogleFonts.plusJakartaSans(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: isDark
          ? AppColors.textDark.withValues(alpha: 0.87)
          : AppColors.textLight.withValues(alpha: 0.87),
      height: 1.6,
    ),
    bodyMedium: GoogleFonts.plusJakartaSans(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: isDark
          ? AppColors.textDark.withValues(alpha: 0.75)
          : AppColors.textLight.withValues(alpha: 0.75),
      height: 1.5,
    ),
    bodySmall: GoogleFonts.plusJakartaSans(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.textMuted,
      height: 1.4,
    ),
    labelLarge: GoogleFonts.plusJakartaSans(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    labelMedium: GoogleFonts.plusJakartaSans(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
    labelSmall: GoogleFonts.plusJakartaSans(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,

    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(
        color: isDark ? AppColors.textDark : AppColors.textLight,
        size: 24,
      ),
      titleTextStyle: GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: isDark ? AppColors.textDark : AppColors.textLight,
      ),
    ),

    cardTheme: CardThemeData(
      elevation: 0,
      color: isDark ? AppColors.darkCard : AppColors.lightCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      margin: EdgeInsets.zero,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? AppColors.darkCardAlt : AppColors.lightCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1.5,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      hintStyle: TextStyle(
        color: AppColors.textMuted.withValues(alpha: 0.7),
        fontSize: 15,
      ),
      labelStyle: TextStyle(
        color: isDark
            ? AppColors.textDark.withValues(alpha: 0.6)
            : AppColors.textLight.withValues(alpha: 0.6),
        fontSize: 15,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        side: const BorderSide(color: AppColors.primary, width: 1.5),
        foregroundColor: AppColors.primary,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
      elevation: 0,
      height: 72,
      indicatorColor: AppColors.primary.withValues(alpha: 0.15),
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? AppColors.primary : AppColors.textMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: isSelected ? AppColors.primary : AppColors.textMuted,
          size: 24,
        );
      }),
    ),

    chipTheme: ChipThemeData(
      backgroundColor:
          isDark ? AppColors.darkCardAlt : AppColors.lightCardAlt,
      selectedColor: AppColors.primary.withValues(alpha: 0.2),
      labelStyle: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor:
          isDark ? AppColors.darkCardElevated : AppColors.textLight,
      contentTextStyle: GoogleFonts.plusJakartaSans(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      elevation: 8,
    ),

    dividerTheme: DividerThemeData(
      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
      thickness: 1,
      space: 0,
    ),

    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),

    iconTheme: IconThemeData(
      color: isDark
          ? AppColors.textDark.withValues(alpha: 0.8)
          : AppColors.textLight.withValues(alpha: 0.8),
      size: 24,
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      elevation: 0,
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      elevation: 0,
      dragHandleColor:
          isDark ? AppColors.darkBorder : AppColors.lightBorderStrong,
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.white;
        return null;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.primary;
        return null;
      }),
    ),

    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.primary,
      thumbColor: AppColors.primary,
    ),
  );
}

ThemeData buildLightTheme() => _buildTheme(Brightness.light);
ThemeData buildDarkTheme() => _buildTheme(Brightness.dark);


extension ColorOpacityX on Color {
  Color withSafeOpacity(double opacity) {
    final normalized = opacity.clamp(0.0, 1.0).toDouble();
    return withValues(alpha: normalized);
  }
}
