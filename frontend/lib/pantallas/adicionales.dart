import 'package:flutter/material.dart';

import '../components/adicional_tile.dart';
import '../components/empty_view.dart';
import '../components/loading_view.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/carrito_service.dart';
import '../theme/app_theme.dart';

class Adicionales extends StatefulWidget {
  const Adicionales({
    super.key,
    required this.item,
    this.cantidad = 1,
    this.token,
    this.usuario,
  });

  final Map<String, dynamic> item;
  final int cantidad;
  final String? token;
  final Map<String, dynamic>? usuario;

  @override
  State<Adicionales> createState() => _AdicionalesState();
}

class _AdicionalesState extends State<Adicionales> {
  late Future<List<Map<String, dynamic>>> _lista;
  final Map<int, int> _cantidades = {};

  @override
  void initState() {
    super.initState();
    _lista = _cargar();
  }

  Future<List<Map<String, dynamic>>> _cargar() async {
    try {
      final r = await ApiService.get('/api/adicionales/');
      final datos = r['adicionales'] ?? r['data'];
      if (datos is List) {
        return datos
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return [
      {'id': 1, 'nombre': 'Huevo', 'precio': 2000},
      {'id': 2, 'nombre': 'Aguacate', 'precio': 3000},
      {'id': 3, 'nombre': 'Queso', 'precio': 2500},
    ];
  }

  void _confirmar() {
    final ads = <AdicionalItem>[];
    for (final e in _cantidades.entries) {
      if (e.value <= 0) continue;
      // precio se rellena al confirmar con datos de la lista en build
    }
    // Se arma desde el snapshot en el botón con closure
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'ADICIONALES', showBack: true),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _lista,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return const EmptyView(message: 'Sin adicionales.');
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final a = list[i];
                      final id = int.tryParse(a['id']?.toString() ?? '') ?? i;
                      final cant = _cantidades[id] ?? 0;
                      final precio =
                          double.tryParse(a['precio']?.toString() ?? '') ?? 0;
                      return AdicionalTile(
                        nombre: a['nombre']?.toString() ?? 'Adicional',
                        precio: precio,
                        cantidad: cant,
                        onIncrement: () =>
                            setState(() => _cantidades[id] = cant + 1),
                        onDecrement: () {
                          if (cant > 0) {
                            setState(() => _cantidades[id] = cant - 1);
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: PrimaryButton(
                label: 'AGREGAR AL CARRITO',
                onPressed: () async {
                  final list = await _lista;
                  final ads = <AdicionalItem>[];
                  for (final a in list) {
                    final id = int.tryParse(a['id']?.toString() ?? '') ?? 0;
                    final cant = _cantidades[id] ?? 0;
                    if (cant <= 0) continue;
                    ads.add(
                      AdicionalItem(
                        id: id,
                        nombre: a['nombre']?.toString() ?? '',
                        precio:
                            double.tryParse(a['precio']?.toString() ?? '') ?? 0,
                        cantidad: cant,
                      ),
                    );
                  }
                  try {
                    CarritoService.instancia.agregar(
                      widget.item,
                      cantidad: widget.cantidad,
                      adicionales: ads,
                    );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Agregado al carrito.')),
                    );
                    Navigator.pop(context);
                  } on FormatException catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(e.message)));
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
