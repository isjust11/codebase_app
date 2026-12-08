import 'package:flutter/material.dart';
import 'package:codebase_app/core/theme/app_color_tokens.dart';

class AppThemes {
  AppThemes._();

  static const Color whiteLilac = Color.fromRGBO(248, 250, 252, 1);
  static const Color blackPearl = Color.fromRGBO(30, 31, 43, 1);
  static const Color brinkPink = Color.fromRGBO(255, 97, 136, 1);
  static const Color juneBud = Color.fromRGBO(186, 215, 97, 1);
  static const Color white = Color.fromRGBO(255, 255, 255, 1);
  static const Color nevada = Color.fromRGBO(105, 109, 119, 1);
  static const Color ebonyClay = Color.fromRGBO(40, 42, 58, 1);

  static String font1 = 'ProductSans';
  static String font2 = 'Roboto';

  /// Builds light/dark [ThemeData] for the selected brand.
  static ThemeData build({required String mode, required String brand}) {
    final brightness = mode == 'dark' ? Brightness.dark : Brightness.light;
    final tokens = AppColorTokens.forBrand(brand, brightness);
    return brightness == Brightness.dark
        ? _darkTheme(tokens)
        : _lightTheme(tokens);
  }

  /// Backward-compatible aliases.
  static ThemeData get lightTheme =>
      build(mode: 'light', brand: AppBrand.purple);

  static ThemeData get darkTheme =>
      build(mode: 'dark', brand: AppBrand.purple);

  static final TextTheme _lightTextTheme = TextTheme(
    headlineLarge: const TextStyle(fontSize: 20.0, color: Colors.black),
    bodyLarge: const TextStyle(fontSize: 16.0, color: Colors.black),
    bodyMedium: const TextStyle(fontSize: 14.0, color: Colors.grey),
    bodySmall: TextStyle(fontSize: 12.0, color: nevada),
    titleLarge: const TextStyle(fontSize: 16.0, color: Colors.black),
    titleMedium: const TextStyle(fontSize: 16.0, color: Colors.black),
    titleSmall: TextStyle(fontSize: 12.0, color: nevada),
  );

  static final TextTheme _darkTextTheme = TextTheme(
    headlineLarge: const TextStyle(fontSize: 20.0, color: Colors.white),
    bodyLarge: const TextStyle(fontSize: 16.0, color: Colors.white),
    bodyMedium: const TextStyle(fontSize: 14.0, color: Colors.grey),
    bodySmall: TextStyle(fontSize: 12.0, color: nevada),
    titleLarge: const TextStyle(fontSize: 16.0, color: Colors.white),
    titleMedium: const TextStyle(fontSize: 16.0, color: Colors.white),
    titleSmall: TextStyle(fontSize: 12.0, color: nevada),
  );

  static ThemeData _lightTheme(AppColorTokens tokens) {
    return ThemeData(
      brightness: Brightness.light,
      fontFamily: font1,
      scaffoldBackgroundColor: whiteLilac,
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.primary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.secondary,
        iconTheme: IconThemeData(color: tokens.onPrimary),
        elevation: 0,
        titleTextStyle: TextStyle(
          color: tokens.onPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      colorScheme: ColorScheme.light(
        primary: tokens.primary,
        secondary: tokens.secondary,
        surface: tokens.surface,
        onPrimary: tokens.onPrimary,
        onSecondary: tokens.onPrimary,
        onSurface: tokens.title,
        error: tokens.error,
      ),
      textTheme: _lightTextTheme,
      cardColor: tokens.surface,
      dividerColor: tokens.border,
      iconTheme: IconThemeData(color: tokens.title),
      buttonTheme: ButtonThemeData(buttonColor: tokens.primary),
      extensions: [tokens],
    );
  }

  static ThemeData _darkTheme(AppColorTokens tokens) {
    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: font1,
      scaffoldBackgroundColor: ebonyClay,
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.primary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.secondary,
        iconTheme: IconThemeData(color: tokens.onPrimary),
        elevation: 0,
        titleTextStyle: TextStyle(
          color: tokens.onPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      colorScheme: ColorScheme.dark(
        primary: tokens.primary,
        secondary: tokens.secondary,
        surface: tokens.surface,
        onPrimary: tokens.onPrimary,
        onSecondary: tokens.onPrimary,
        onSurface: tokens.title,
        error: tokens.error,
      ),
      textTheme: _darkTextTheme,
      cardColor: tokens.surface,
      dividerColor: tokens.border,
      iconTheme: IconThemeData(color: tokens.title),
      buttonTheme: ButtonThemeData(buttonColor: tokens.primary),
      extensions: [tokens],
    );
  }
}
