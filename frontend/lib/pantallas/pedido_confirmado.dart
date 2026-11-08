import 'package:flutter/material.dart';

import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/pedido_estados.dart';
import '../theme/app_theme.dart';
import 'estado_pedido.dart';
import 'menu.dart';

class PedidoConfirmado extends StatelessWidget {
  const PedidoConfirmado({
    super.key,
    required this.pedido,
    this.token,
    this.usuario,
  });

  final Map<String, dynamic> pedido;
  final String? token;
  final Map<String, dynamic>? usuario;

  @override
  Widget build(BuildContext context) {
    final mesa = pedido['mesas'] is Map
        ? (pedido['mesas'] as Map)['numero']
        : pedido['mesa'];
    final estado = PedidoEstados.normalizar(pedido['estado']?.toString());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const ScreenHeader(title: 'PEDIDO CONFIRMADO'),
              const Spacer(),
              const Icon(
                Icons.check_circle,
                color: AppColors.available,
                size: 80,
              ),
              const SizedBox(height: 16),
              Text(
                'Pedido #${pedido['id'] ?? '—'}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Mesa ${mesa ?? '—'}',
                style: const TextStyle(color: Colors.white70),
              ),
              Text(
                'Total: \$${pedido['total'] ?? 0} COP',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              Text(
                PedidoEstados.mensajeCliente(estado),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60, fontSize: 14),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'SEGUIR PEDIDO',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EstadoPedido(
                        pedido: pedido,
                        token: token,
                        usuario: usuario,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'VOLVER AL MENÚ',
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Menu(token: token, usuario: usuario),
                    ),
                    (r) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
