import 'package:flutter/material.dart';

import '../services/pedido_estados.dart';
import '../theme/app_theme.dart';

class TimelineEstado extends StatelessWidget {
  const TimelineEstado({super.key, required this.estadoActual});

  final String estadoActual;

  static const pasos = PedidoEstados.flujo;

  int get _index {
    final e = estadoActual.trim().toLowerCase();
    final index = pasos.indexWhere((paso) => paso.toLowerCase() == e);
    return index < 0 ? 0 : index;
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
