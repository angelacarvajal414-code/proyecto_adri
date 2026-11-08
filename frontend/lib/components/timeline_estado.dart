import 'package:flutter/material.dart';
import '../services/pedido_estados.dart';
import '../theme/app_theme.dart';

class TimelineEstado extends StatelessWidget {
  const TimelineEstado({super.key, required this.estadoActual});
  final String estadoActual;

  @override
  Widget build(BuildContext context) {
    final idx = PedidoEstados.indiceTimeline(estadoActual);
    if (idx < 0) {
      return const Text(
        'Pedido cancelado',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.redAccent, fontSize: 16),
      );
    }
    return Column(
      children: List.generate(PedidoEstados.flujoCliente.length, (i) {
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
                PedidoEstados.flujoCliente[i],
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
