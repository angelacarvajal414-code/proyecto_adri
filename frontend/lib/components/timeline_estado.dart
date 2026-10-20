import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TimelineEstado extends StatelessWidget {
  const TimelineEstado({super.key, required this.estadoActual});

  final String estadoActual;

  static const pasos = ['Preparando', 'En camino', 'Entregado'];

  int get _index {
    final e = estadoActual.toLowerCase();
    if (e.contains('entreg')) return 2;
    if (e.contains('camino') || e.contains('listo')) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _index;
    return Column(
      children: [
        for (var i = 0; i < pasos.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Icon(
                  i <= idx ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: i <= idx ? AppColors.available : Colors.white38,
                ),
                const SizedBox(width: 12),
                Text(
                  pasos[i],
                  style: TextStyle(
                    color: i <= idx ? Colors.white : Colors.white54,
                    fontWeight: i == idx ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
