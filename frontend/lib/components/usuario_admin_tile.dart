import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class UsuarioAdminTile extends StatelessWidget {
  const UsuarioAdminTile({
    super.key,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.onEdit,
  });

  final String nombre;
  final String correo;
  final String rol;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final inicial = nombre.isNotEmpty ? nombre[0].toUpperCase() : '?';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary,
            child: Text(inicial, style: const TextStyle(color: Colors.white)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  correo,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
                Text(
                  rol.toUpperCase(),
                  style: const TextStyle(color: AppColors.primary, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white70),
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}
