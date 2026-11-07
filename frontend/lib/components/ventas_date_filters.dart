import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Selectores Año / Mes / Día (null = todos).
class VentasDateFilters extends StatelessWidget {
  const VentasDateFilters({
    super.key,
    required this.anio,
    required this.mes,
    required this.dia,
    required this.onChanged,
  });

  final int? anio;
  final int? mes;
  final int? dia;
  final void Function(int? anio, int? mes, int? dia) onChanged;

  static final _anios = List.generate(
    6,
    (i) => DateTime.now().year - i,
  );

  static const _meses = [
    (1, 'Ene'),
    (2, 'Feb'),
    (3, 'Mar'),
    (4, 'Abr'),
    (5, 'May'),
    (6, 'Jun'),
    (7, 'Jul'),
    (8, 'Ago'),
    (9, 'Sep'),
    (10, 'Oct'),
    (11, 'Nov'),
    (12, 'Dic'),
  ];

  @override
  Widget build(BuildContext context) {
    final diasMax = mes == null
        ? 31
        : DateTime(anio ?? DateTime.now().year, mes! + 1, 0).day;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FILTRAR POR FECHA',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _chipDropdown<int>(
                  label: 'Año',
                  value: anio,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todos')),
                    ..._anios.map(
                      (y) => DropdownMenuItem(value: y, child: Text('$y')),
                    ),
                  ],
                  onChanged: (v) => onChanged(v, mes, dia),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chipDropdown<int>(
                  label: 'Mes',
                  value: mes,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todos')),
                    ..._meses.map(
                      (m) => DropdownMenuItem(
                        value: m.$1,
                        child: Text(m.$2),
                      ),
                    ),
                  ],
                  onChanged: (v) {
                    final d = dia;
                    final maxD = v == null
                        ? 31
                        : DateTime(anio ?? DateTime.now().year, v + 1, 0).day;
                    onChanged(anio, v, d != null && d > maxD ? null : d);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chipDropdown<int>(
                  label: 'Día',
                  value: dia,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todos')),
                    ...List.generate(
                      diasMax,
                      (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text('${i + 1}'),
                      ),
                    ),
                  ],
                  onChanged: (v) => onChanged(anio, mes, v),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chipDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T?>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF121212),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: value != null ? AppColors.primary : AppColors.cardBorder,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T?>(
              isExpanded: true,
              value: value,
              dropdownColor: AppColors.cardDark,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              iconEnabledColor: AppColors.primary,
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
