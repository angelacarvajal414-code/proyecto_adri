import 'package:flutter/material.dart';
import '../services/pedido_estados.dart';
import '../theme/app_theme.dart';

/// Barra horizontal de filtros por estado de pedido.
class PedidosEstadoChips extends StatelessWidget {
  const PedidosEstadoChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// null = Todos
  final String? selected;
  final ValueChanged<String?> onSelected;

  static const _opciones = <String?>[
    null,
    PedidoEstados.pendiente,
    PedidoEstados.preparando,
    PedidoEstados.listo,
    PedidoEstados.enCamino,
    PedidoEstados.entregado,
    PedidoEstados.cancelado,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Text(
            'ESTADOS',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _opciones.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final value = _opciones[i];
              final label = value ?? 'Todos';
              final isSelected = selected == value;
              return FilterChip(
                label: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontSize: 12,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
                selected: isSelected,
                onSelected: (_) => onSelected(value),
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.cardDark,
                checkmarkColor: Colors.white,
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.cardBorder,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}
