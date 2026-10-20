import 'package:flutter/material.dart';

/// Colores y estilos alineados con el Figma de El Rincón de Adri.
class AppColors {
  static const Color background = Colors.black;
  static const Color primary = Color(0xFFC41E1E);
  static const Color primaryDark = Color(0xFFB81418);
  static const Color primaryButton = Color(0xFFB71C1C);
  static const Color cardDark = Color(0xFF1A1A1A);
  static const Color cardBorder = Color(0xFF2A2A2A);
  static const Color surface = Color(0xFF121212);
  static const Color available = Color(0xFF4CAF50);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;
  static const Color textMuted = Colors.white54;
  static const Color navBar = Color(0xFF1A0A0A);
}

class AppTheme {
  static const double radiusPill = 28;
  static const double radiusCard = 16;
  static const double radiusInput = 24;

  static InputDecoration redInput({
    String? hint,
    Widget? suffixIcon,
    String? label,
  }) {
    return InputDecoration(
      hintText: hint,
      labelText: label,
      hintStyle: const TextStyle(color: Colors.white54),
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: AppColors.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusInput),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusInput),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusInput),
        borderSide: BorderSide.none,
      ),
    );
  }

  static ButtonStyle primaryButtonStyle({double height = 52}) {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.primaryButton,
      foregroundColor: Colors.white,
      minimumSize: Size(double.infinity, height),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      textStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.0,
      ),
    );
  }

  static Widget screenTitle(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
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

  static Widget errorBox({
    required String title,
    required String message,
    Widget? child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary, width: 1),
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
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
          if (child != null) ...[const SizedBox(height: 8), child],
        ],
      ),
    );
  }
}

/// Bottom navigation bar estilo Figma (fondo oscuro + acento rojo).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.showCocina = false,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool showCocina;

  @override
  Widget build(BuildContext context) {
    final items = <_NavItem>[
      const _NavItem(Icons.home_outlined, Icons.home, 'HOME'),
      const _NavItem(Icons.restaurant_menu_outlined, Icons.restaurant_menu, 'MENÚ'),
      const _NavItem(Icons.shopping_cart_outlined, Icons.shopping_cart, 'CARRITO'),
      if (showCocina)
        const _NavItem(Icons.soup_kitchen_outlined, Icons.soup_kitchen, 'COCINA')
      else
        const _NavItem(Icons.receipt_long_outlined, Icons.receipt_long, 'PEDIDOS'),
      const _NavItem(Icons.person_outline, Icons.person, 'YO'),
    ];

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A0A0A), Color(0xFF8B1515)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final item = items[i];
              final selected = i == currentIndex;
              return InkWell(
                onTap: () => onTap(i),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        selected ? item.activeIcon : item.icon,
                        color: selected ? Colors.white : Colors.white70,
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.white70,
                          fontSize: 10,
                          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.activeIcon, this.label);
  final IconData icon;
  final IconData activeIcon;
  final String label;
}
