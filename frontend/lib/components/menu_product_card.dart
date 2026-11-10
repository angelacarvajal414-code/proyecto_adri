import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'producto_imagen.dart';

class MenuProductCard extends StatelessWidget {
  const MenuProductCard({
    super.key,
    required this.nombre,
    required this.precio,
    required this.disponible,
    required this.imagen,
    required this.onTap,
    this.onPedir,
  });

  final String nombre;
  final String precio;
  final bool disponible;
  final String? imagen;
  final VoidCallback onTap;
  final VoidCallback? onPedir;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: productoImagen(
                imagen,
                nombre,
                width: double.infinity,
                height: double.infinity,
                borderRadius: BorderRadius.zero,
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      precio,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      disponible ? 'Disponible' : 'Agotado',
                      style: TextStyle(
                        color: disponible
                            ? AppColors.available
                            : Colors.redAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (onPedir != null) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 32,
                        child: ElevatedButton(
                          onPressed: disponible ? onPedir : null,
                          style: AppTheme.primaryButtonStyle(height: 32),
                          child: const Text(
                            'PEDIR AHORA',
                            style: TextStyle(fontSize: 10, letterSpacing: 0.5),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
