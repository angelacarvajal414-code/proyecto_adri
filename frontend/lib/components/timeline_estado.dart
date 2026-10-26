import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Timeline alineado a estados del backend.
class TimelineEstado extends StatelessWidget {
  const TimelineEstado({super.key, required this.estadoActual});
  final String estadoActual;

  static const _pasos = ['Preparando', 'En camino', 'Entregado'];

  int get _indice {
    final e = estadoActual.toLowerCase();
    if (e.contains('cancel')) return -1;
    if (e.contains('entreg')) return 2;
    if (e.contains('camino')) return 1;
    if (e.contains('prep') || e.contains('pend') || e.contains('listo')) {
      return 0;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _indice;
    if (idx < 0) {
      return const Text(
        'Pedido cancelado',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.redAccent, fontSize: 16),
      );
    }
    return Column(
      children: List.generate(_pasos.length, (i) {
        final done = i <= idx;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: done ? AppColors.primary : Colors.white38,
              ),
              const SizedBox(width: 12),
              Text(
                _pasos[i],
                style: TextStyle(
                  color: done ? Colors.white : Colors.white54,
                  fontWeight: done ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
