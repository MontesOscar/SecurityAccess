import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const marca = Color(0xFF143D59);
const fondoApp = Color(0xFFF7F7F8);
const tinta = Color(0xFF1A1A1A);
const textoSecundario = Color(0xFF6B6B70);
const lineaSuave = Color(0xFFE6E6E8);
const verdeEstado = Color(0xFF1F7A4D);
const fondoVerde = Color(0xFFE7F5EE);
const rojoEstado = Color(0xFFB42318);
const ambarEstado = Color(0xFFB54708);
const fondoAmbar = Color(0xFFFFF6E8);
const fondoMarca = Color(0xFFE8EEF3);
const fondoNeutro = Color(0xFFF2F2F4);

ThemeData temaSecurityAccess() {
  final esquema =
      ColorScheme.fromSeed(
        seedColor: marca,
        brightness: Brightness.light,
      ).copyWith(
        primary: marca,
        onPrimary: Colors.white,
        primaryContainer: fondoMarca,
        onPrimaryContainer: marca,
        secondary: textoSecundario,
        onSecondary: Colors.white,
        tertiary: verdeEstado,
        onTertiary: Colors.white,
        error: rojoEstado,
        onError: Colors.white,
        surface: Colors.white,
        onSurface: tinta,
        outline: lineaSuave,
        outlineVariant: lineaSuave,
      );
  const forma = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  final borde = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: lineaSuave),
  );
  final base = ThemeData(
    colorScheme: esquema,
    useMaterial3: true,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: fondoApp,
    splashFactory: InkRipple.splashFactory,
  );
  final texto = TextTheme(
    headlineMedium: const TextStyle(
      fontSize: 32,
      height: 1.15,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
      color: tinta,
    ),
    headlineSmall: const TextStyle(
      fontSize: 28,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: tinta,
    ),
    titleLarge: const TextStyle(
      fontSize: 20,
      height: 1.25,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
      color: tinta,
    ),
    titleMedium: const TextStyle(
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: tinta,
    ),
    bodyLarge: const TextStyle(
      fontSize: 16,
      height: 1.45,
      fontWeight: FontWeight.w400,
      color: tinta,
    ),
    bodyMedium: const TextStyle(
      fontSize: 15,
      height: 1.45,
      fontWeight: FontWeight.w400,
      color: tinta,
    ),
    bodySmall: const TextStyle(
      fontSize: 13,
      height: 1.4,
      fontWeight: FontWeight.w400,
      color: textoSecundario,
    ),
    labelLarge: const TextStyle(
      fontSize: 14,
      height: 1.2,
      fontWeight: FontWeight.w600,
      color: tinta,
    ),
  ).apply(fontFamily: 'Inter');

  return base.copyWith(
    textTheme: texto,
    primaryTextTheme: texto,
    iconTheme: const IconThemeData(color: tinta, size: 22),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: fondoApp,
      surfaceTintColor: fondoApp,
      foregroundColor: tinta,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: texto.titleMedium?.copyWith(fontSize: 17),
      iconTheme: const IconThemeData(color: tinta, size: 22),
    ),
    cardTheme: const CardThemeData(
      elevation: 0,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: lineaSuave),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: borde,
      enabledBorder: borde,
      focusedBorder: borde.copyWith(borderSide: const BorderSide(color: marca)),
      errorBorder: borde.copyWith(
        borderSide: const BorderSide(color: rojoEstado),
      ),
      focusedErrorBorder: borde.copyWith(
        borderSide: const BorderSide(color: rojoEstado),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: texto.bodyMedium?.copyWith(color: textoSecundario),
      hintStyle: texto.bodyMedium?.copyWith(color: textoSecundario),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: marca,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFD5D8DC),
        elevation: 0,
        shape: forma,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: tinta,
        side: const BorderSide(color: lineaSuave),
        shape: forma,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: marca,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: marca,
      foregroundColor: Colors.white,
      elevation: 0,
      highlightElevation: 0,
      extendedPadding: EdgeInsets.symmetric(horizontal: 20),
      extendedTextStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      shape: forma,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white,
      selectedColor: fondoMarca,
      side: const BorderSide(color: lineaSuave),
      shape: const StadiumBorder(),
      labelStyle: texto.labelLarge?.copyWith(fontSize: 13),
      secondaryLabelStyle: texto.labelLarge?.copyWith(
        fontSize: 13,
        color: marca,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: tinta,
      contentTextStyle: texto.bodyMedium?.copyWith(color: Colors.white),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      iconColor: textoSecundario,
      textColor: tinta,
    ),
    dividerTheme: const DividerThemeData(
      color: lineaSuave,
      thickness: 1,
      space: 1,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 64,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      indicatorColor: fondoMarca,
      labelTextStyle: WidgetStateProperty.resolveWith((estados) {
        final activo = estados.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: activo ? FontWeight.w600 : FontWeight.w500,
          color: activo ? marca : textoSecundario,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((estados) {
        final activo = estados.contains(WidgetState.selected);
        return IconThemeData(size: 22, color: activo ? marca : textoSecundario);
      }),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: marca),
  );
}
