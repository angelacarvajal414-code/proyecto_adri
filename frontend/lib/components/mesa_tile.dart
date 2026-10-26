import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MesaTile extends StatelessWidget {
  const MesaTile({
    super.key,
    required this.numero,
    required this.estado,
    this.capacidad,
    this.onTap,
  });

  final String numero;
  final String estado;
  final String? capacidad;
  final VoidCallback? onTap;

  Color get _color {
    final s = estado.toLowerCase();
    if (s.contains('ocup')) return Colors.redAccent;
    if (s.contains('reserv')) return Colors.orangeAccent;
    return AppColors.available;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardDark,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _color, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Mesa $numero',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                estado.toUpperCase(),
                style: TextStyle(color: _color, fontWeight: FontWeight.w600),
              ),
              if (capacidad != null)
                Text(
                  'Cap. $capacidad',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
