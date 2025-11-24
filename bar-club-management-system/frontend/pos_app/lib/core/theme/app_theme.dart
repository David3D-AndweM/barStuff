import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  // Material 3 Color Scheme - Modern and vibrant
  static const Color primaryColor = Color(0xFF1E88E5); // Blue 600
  static const Color secondaryColor = Color(0xFF26A69A); // Teal 400
  static const Color tertiaryColor = Color(0xFF7E57C2); // Deep Purple 400
  static const Color accentColor = Color(0xFFFF6F00); // Orange 900
  static const Color errorColor = Color(0xFFE53935); // Red 600
  static const Color successColor = Color(0xFF43A047); // Green 600
  static const Color warningColor = Color(0xFFFB8C00); // Orange 600

  static const Color backgroundColor = Color(0xFFFCFCFF);
  static const Color surfaceColor = Colors.white;
  static const Color surfaceVariantColor = Color(0xFFF3F4F9);
  static const Color textPrimaryColor = Color(0xFF1C1B1F);
  static const Color textSecondaryColor = Color(0xFF49454F);

  // Material 3 Light Theme
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: primaryColor,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFBBDEFB),
      onPrimaryContainer: const Color(0xFF001D35),

      secondary: secondaryColor,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFB2DFDB),
      onSecondaryContainer: const Color(0xFF002019),

      tertiary: tertiaryColor,
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFE1BEE7),
      onTertiaryContainer: const Color(0xFF1A0A2E),

      error: errorColor,
      onError: Colors.white,
      errorContainer: const Color(0xFFFFCDD2),
      onErrorContainer: const Color(0xFF410002),

      background: backgroundColor,
      onBackground: textPrimaryColor,

      surface: surfaceColor,
      onSurface: textPrimaryColor,
      surfaceVariant: surfaceVariantColor,
      onSurfaceVariant: textSecondaryColor,

      outline: const Color(0xFF79747E),
      outlineVariant: const Color(0xFFCAC4D0),

      shadow: Colors.black,
      scrim: Colors.black,

      inverseSurface: const Color(0xFF313033),
      onInverseSurface: const Color(0xFFF4EFF4),
      inversePrimary: const Color(0xFF90CAF9),
    ),

    scaffoldBackgroundColor: backgroundColor,

    // App Bar Theme - Material 3 with elevation tint
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 3,
      centerTitle: false,
      backgroundColor: surfaceColor,
      foregroundColor: textPrimaryColor,
      surfaceTintColor: primaryColor,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w500,
        color: textPrimaryColor,
        letterSpacing: 0,
      ),
      iconTheme: IconThemeData(
        color: textPrimaryColor,
        size: 24,
      ),
    ),

    // Card Theme - Material 3 elevated cards
    cardTheme: CardThemeData(
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.1),
      surfaceTintColor: primaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    ),

    // Elevated Button - Material 3 with proper padding
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 1,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // Filled Button - Material 3
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // Text Button - Material 3
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        minimumSize: const Size(48, 40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // Icon Button - Material 3
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        iconSize: 24,
      ),
    ),

    // Floating Action Button - Material 3
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 3,
      highlightElevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      sizeConstraints: BoxConstraints.tightFor(width: 56, height: 56),
      iconSize: 24,
    ),

    // Input Decoration - Material 3
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceVariantColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      hintStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textSecondaryColor.withOpacity(0.6),
      ),
    ),

    // Bottom Navigation Bar - Material 3
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      elevation: 3,
      backgroundColor: surfaceColor,
      selectedItemColor: primaryColor,
      unselectedItemColor: textSecondaryColor,
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      selectedLabelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ),
    ),

    // Navigation Bar (Material 3)
    navigationBarTheme: NavigationBarThemeData(
      elevation: 3,
      backgroundColor: surfaceColor,
      indicatorColor: const Color(0xFFBBDEFB),
      height: 80,
      labelTextStyle: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: primaryColor,
          );
        }
        return TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: textSecondaryColor,
        );
      }),
    ),

    // Drawer Theme - Material 3
    drawerTheme: const DrawerThemeData(
      backgroundColor: surfaceColor,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
    ),

    // List Tile Theme - Material 3
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      minLeadingWidth: 24,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),

    // Chip Theme - Material 3
    chipTheme: ChipThemeData(
      backgroundColor: surfaceVariantColor,
      deleteIconColor: textSecondaryColor,
      labelStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),

    // Divider Theme - Material 3
    dividerTheme: DividerThemeData(
      color: const Color(0xFFCAC4D0).withOpacity(0.5),
      space: 1,
      thickness: 1,
    ),

    // Dialog Theme - Material 3
    dialogTheme: DialogThemeData(
      elevation: 3,
      backgroundColor: surfaceColor,
      surfaceTintColor: primaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      titleTextStyle: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w400,
        color: textPrimaryColor,
      ),
    ),

    // Bottom Sheet Theme - Material 3
    bottomSheetTheme: const BottomSheetThemeData(
      elevation: 3,
      backgroundColor: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
    ),

    // Snackbar Theme - Material 3
    snackBarTheme: SnackBarThemeData(
      elevation: 6,
      backgroundColor: const Color(0xFF313033),
      contentTextStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: Colors.white,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      behavior: SnackBarBehavior.floating,
      actionTextColor: const Color(0xFF90CAF9),
    ),

    // Typography - Material 3
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w400, letterSpacing: -0.25, color: textPrimaryColor),
      displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.w400, letterSpacing: 0, color: textPrimaryColor),
      displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w400, letterSpacing: 0, color: textPrimaryColor),

      headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w400, letterSpacing: 0, color: textPrimaryColor),
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w400, letterSpacing: 0, color: textPrimaryColor),
      headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w500, letterSpacing: 0, color: textPrimaryColor),

      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: 0, color: textPrimaryColor),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15, color: textPrimaryColor),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1, color: textPrimaryColor),

      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.5, color: textPrimaryColor),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25, color: textPrimaryColor),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4, color: textSecondaryColor),

      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1, color: textPrimaryColor),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5, color: textPrimaryColor),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5, color: textSecondaryColor),
    ),

    // Page Transitions Duration
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),

    // Material Tap Target Size
    materialTapTargetSize: MaterialTapTargetSize.padded,

    // Visual Density
    visualDensity: VisualDensity.standard,

    // Splash Factory - Ripple effects
    splashFactory: InkRipple.splashFactory,
  );

  // Helper methods for quick color access
  static Color get success => successColor;
  static Color get warning => warningColor;
  static Color get info => secondaryColor;
}
