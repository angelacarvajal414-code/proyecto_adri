import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Colors.black;
  static const Color primary = Color(0xFFC41E1E);
  static const Color primaryDark = Color(0xFFB81418);
  static const Color cardDark = Color(0xFF1A1A1A);
  static const Color cardBorder = Color(0xFF2A2A2A);
  static const Color available = Color(0xFF4CAF50);
  /// Textos secundarios (inicio, labels suaves)
  static const Color textMuted = Color(0xFF9E9E9E);
  static const Color textSecondary = Color(0xFFBDBDBD);
}

class AppTheme {
  static const double radiusPill = 28;
  static const double radiusInput = 24;
  static const double radiusCard = 16;

  static InputDecoration redInput({String? hint, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: AppColors.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusInput),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusInput),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusInput),
        borderSide: const BorderSide(color: Colors.white24),
      ),
    );
  }

  static ButtonStyle primaryButtonStyle({double height = 52}) {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      minimumSize: Size(double.infinity, height),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusPill),
      ),
      textStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  static Widget screenTitle(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  static Widget logo({double height = 100}) {
    return Image.asset(
      'assets/imagenes/logo.png',
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Icon(
        Icons.restaurant_menu,
        size: height * 0.7,
        color: AppColors.primary,
      ),
    );
  }

  static Widget errorBox({required String title, required String message}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
