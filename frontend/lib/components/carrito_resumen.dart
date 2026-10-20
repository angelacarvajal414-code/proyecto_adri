import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CarritoResumen extends StatelessWidget {
  const CarritoResumen({
    super.key,
    required this.total,
    required this.mesaSeleccionada,
    required this.mesas,
    required this.onMesaChanged,
    required this.onConfirmar,
    required this.enviando,
    this.errorStock,
  });

  final double total;
  final String mesaSeleccionada;
  final List<String> mesas;
  final ValueChanged<String> onMesaChanged;
  final VoidCallback onConfirmar;
  final bool enviando;
  final String? errorStock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (errorStock != null) ...[
            Text(
              errorStock!,
              style: const TextStyle(color: Colors.orangeAccent, fontSize: 13),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              const Text('Mesa:', style: TextStyle(color: Colors.white70)),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: mesaSeleccionada,
                      isExpanded: true,
                      dropdownColor: AppColors.primaryDark,
                      style: const TextStyle(color: Colors.white),
                      items: mesas
                          .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) onMesaChanged(v);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TOTAL',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '\$${total.toStringAsFixed(0)} COP',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: enviando ? null : onConfirmar,
            style: AppTheme.primaryButtonStyle(height: 52),
            child: Text(enviando ? 'ENVIANDO...' : 'CONFIRMAR PEDIDO'),
          ),
        ],
      ),
    );
  }
}
