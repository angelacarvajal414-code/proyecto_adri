import 'package:flutter/material.dart';
import '../services/pedido_estados.dart';

class EstadoPedidoInfo extends StatelessWidget {
  const EstadoPedidoInfo({
    super.key,
    required this.pedidoId,
    required this.mesa,
    required this.total,
    required this.estado,
  });

  final dynamic pedidoId;
  final dynamic mesa;
  final dynamic total;
  final String estado;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Pedido #${pedidoId ?? '—'}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Mesa ${mesa ?? '—'} · \$${total ?? 0}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 8),
        Text(
          PedidoEstados.mensajeCliente(estado),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white60, fontSize: 13),
        ),
      ],
    );
  }
}
