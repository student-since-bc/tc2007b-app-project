import 'package:flutter/material.dart';

class AppColors {
  static const primaryText = Color(0xFF003979);
  static const highlight = Color(0xFF8596BD);
  static const crimson = Color(0xFFC60A45);
  static const yellow = Color(0xFFFFC423);
  static const brightyellow = Color(0xFFFFF000);
  static const lime = Color(0xFFD5E14D);
  static const red = Color(0xFFED1848);

  // Neutrales y estados: antes estaban escritos a mano en otras pantallas
  static const white = Color(0xFFFFFFFF);
  static const orange = Color(0xFFFF8200);
  static const error = Color(0xFFBA1A1A);
}

// Tipografía: tamaños, grosor y espaciado de TODOS los textos de la app.
// Los tamaños y pesos de los estilos base son los de Material 3.
class AppText {
  // Familia de letra (null = la de la plataforma). Para usar otra, agrégala en
  // pubspec.yaml (sección fonts) y escribe aquí su nombre, p. ej. 'Poppins'.
  static const String? fontFamily = null;

  // ---- Estilos base (los usa todo el texto de la app) ----
  static const displayLarge = TextStyle(fontSize: 57, fontWeight: FontWeight.w400);
  static const displayMedium = TextStyle(fontSize: 45, fontWeight: FontWeight.w400);
  static const displaySmall = TextStyle(fontSize: 36, fontWeight: FontWeight.w400);
  static const headlineLarge = TextStyle(fontSize: 34, fontWeight: FontWeight.bold);
  static const headlineMedium = TextStyle(fontSize: 30, fontWeight: FontWeight.bold);
  static const headlineSmall = TextStyle(fontSize: 26, fontWeight: FontWeight.bold);
  static const titleLarge = TextStyle(fontSize: 24, fontWeight: FontWeight.bold);
  static const titleMedium = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
  static const titleSmall = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
  static const bodyLarge = TextStyle(fontSize: 16, fontWeight: FontWeight.w400);
  static const bodyMedium = TextStyle(fontSize: 14, fontWeight: FontWeight.w400);
  static const bodySmall = TextStyle(fontSize: 12, fontWeight: FontWeight.w400);
  static const labelLarge = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);
  static const labelMedium = TextStyle(fontSize: 12, fontWeight: FontWeight.w500);
  static const labelSmall = TextStyle(fontSize: 11, fontWeight: FontWeight.w500);

  // ---- Estilos puntuales (antes estaban escritos a mano en cada pantalla) ----
  // Casilla del código de verificación (login_code.dart)
  static const codigo = TextStyle(fontSize: 24, letterSpacing: 8);
  // Correo del usuario en Perfil (profile_screen.dart)
  static const nombrePerfil = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
  // Porcentaje junto a cada barra de Consultas (data_screen.dart)
  static const porcentaje = TextStyle(fontWeight: FontWeight.bold);
  // Correo resaltado del aviso de privacidad (privacy_notice.dart)
  static final destacado = bodyLarge.copyWith(fontWeight: FontWeight.bold);
}

// Le pone a un estilo el color de texto de la app
TextStyle _texto(TextStyle estilo) => estilo.copyWith(color: AppColors.primaryText);

final appTheme = ThemeData(
  useMaterial3: true,
  fontFamily: AppText.fontFamily,
  scaffoldBackgroundColor: AppColors.white,

  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primaryText,
    brightness: Brightness.light,
    primary: AppColors.primaryText,
    onPrimary: AppColors.white,
    secondary: AppColors.crimson,
    onSecondary: AppColors.white,
    tertiary: AppColors.red,
    onTertiary: AppColors.white,
    surface: AppColors.white,
    onSurface: AppColors.primaryText,
    // Fondo de las burbujas del asistente en el chat (antes gris)
    surfaceContainerHighest: AppColors.lime,
    error: AppColors.error,
    onError: AppColors.white,
  ),

  // Fondo de todas las tarjetas (Card)
  cardTheme: const CardThemeData(
    color: AppColors.white,
    surfaceTintColor: AppColors.highlight,
  ),

  textTheme: TextTheme(
    displayLarge: _texto(AppText.displayLarge),
    displayMedium: _texto(AppText.displayMedium),
    displaySmall: _texto(AppText.displaySmall),
    headlineLarge: _texto(AppText.headlineLarge),
    headlineMedium: _texto(AppText.headlineMedium),
    headlineSmall: _texto(AppText.headlineSmall),
    titleLarge: _texto(AppText.titleLarge),
    titleMedium: _texto(AppText.titleMedium),
    titleSmall: _texto(AppText.titleSmall),
    bodyLarge: _texto(AppText.bodyLarge),
    bodyMedium: _texto(AppText.bodyMedium),
    bodySmall: _texto(AppText.bodySmall),
    labelLarge: _texto(AppText.labelLarge),
    labelMedium: _texto(AppText.labelMedium),
    labelSmall: _texto(AppText.labelSmall),
  ),

  textSelectionTheme: const TextSelectionThemeData(
    cursorColor: AppColors.primaryText,
    selectionColor: AppColors.highlight,
    selectionHandleColor: AppColors.primaryText,
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: AppColors.white,
      backgroundColor: AppColors.primaryText,
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.crimson,
      side: const BorderSide(color: AppColors.crimson),
    ),
  ),

  // Barra de navegación: resaltado de la pestaña actual
  navigationBarTheme: const NavigationBarThemeData(
    indicatorColor: AppColors.lime,
  ),

  // Etiquetas (Chip): fondo
  chipTheme: const ChipThemeData(
    backgroundColor: AppColors.yellow,
  ),
);
