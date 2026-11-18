import 'package:flutter/material.dart';

import '../components/adicional_cantidad_tile.dart';
import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/adicional_service.dart';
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
    _lista = AdicionalService.listar();
  }

  void _recargar() => setState(() => _lista = AdicionalService.listar());

  Future<void> _agregarAlCarrito() async {
    try {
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
            precio: double.tryParse(a['precio']?.toString() ?? '') ?? 0,
            cantidad: cant,
          ),
        );
      }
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
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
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
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudieron cargar adicionales.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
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
                      return AdicionalCantidadTile(
                        nombre: a['nombre']?.toString() ?? 'Adicional',
                        precio: precio,
                        cantidad: cant,
                        imagenUrl: a['imagen']?.toString() ?? '',
                        onMenos: () {
                          if (cant > 0) {
                            setState(() => _cantidades[id] = cant - 1);
                          }
                        },
                        onMas: () => setState(() => _cantidades[id] = cant + 1),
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
                onPressed: _agregarAlCarrito,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
