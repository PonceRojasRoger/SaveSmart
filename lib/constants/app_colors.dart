import 'package:flutter/material.dart';

class AppColors {
  // Colores principales
  static const Color primary = Color(0xFF4ECDC4);
  static const Color primaryColor = Color(
    0xFF4ECDC4,
  ); // Alias para compatibilidad
  static const Color primaryDark = Color(0xFF44A08D);

  // Colores de fondo
  static const Color background = Color(0xFF1A1A2E);
  static const Color surface = Color(0xFF16213E);

  // Colores de texto
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFB8B8B8);

  // Colores de estado
  static const Color success = Colors.green;
  static const Color error = Colors.red;
  static const Color warning = Colors.orange;

  // Colores de borde
  static const Color borderLight = Color(0xFFB8B8B8);

  // Gradientes
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
