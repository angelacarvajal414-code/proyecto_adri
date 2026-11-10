import 'package:flutter/material.dart';
import '../services/pedido_estados.dart';
import '../theme/app_theme.dart';

class PedidoMeseroCard extends StatelessWidget {
  const PedidoMeseroCard({
    super.key,
    required this.id,
    required this.estado,
    required this.total,
    this.mesa,
    required this.acciones,
    required this.onAccion,
  });

  final dynamic id;
  final String estado;
  final dynamic total;
  final dynamic mesa;
  final List<({String label, String estado})> acciones;
  final void Function(String nuevoEstado) onAccion;

  @override
  Widget build(BuildContext context) {
    final etiqueta = PedidoEstados.etiqueta(estado);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pedido #$id',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Mesa ${mesa ?? '—'} · \$${total ?? 0}',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            etiqueta,
            style: TextStyle(
              color: PedidoEstados.esCancelado(estado)
                  ? Colors.redAccent
                  : Colors.orangeAccent,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (acciones.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: acciones.map((a) {
                final esCancel = a.estado == PedidoEstados.cancelado;
                return ElevatedButton(
                  onPressed: () => onAccion(a.estado),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        esCancel ? Colors.redAccent : AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(a.label, style: const TextStyle(fontSize: 12)),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
