import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/carrito_service.dart';
import 'registro.dart';

class Carrito extends StatefulWidget {
  const Carrito({super.key, required this.token});

  final String? token;

  @override
  State<Carrito> createState() => _CarritoState();
}

class _CarritoState extends State<Carrito> {
  bool _enviando = false;

  Future<void> _confirmarPedido() async {
    final token = widget.token;
    final carrito = CarritoService.instancia;
    if (token == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const Registro()),
      );
      return;
    }
    if (carrito.items.isEmpty || _enviando) return;

    setState(() => _enviando = true);
    try {
      final respuesta = await ApiService.post(
        '/api/pedidos/',
        {
          'productos': carrito.items
              .map(
                (item) => {
                  'menu_id': item.menuId,
                  'cantidad': item.cantidad,
                  'adicionales': <Map<String, dynamic>>[],
                },
              )
              .toList(),
        },
        token: token,
      );
      if (!mounted) return;

      carrito.limpiar();
      final pedido = respuesta['pedido'];
      final pedidoId = pedido is Map ? pedido['id']?.toString() : null;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF211111),
          title: const Text(
            'Pedido confirmado',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            pedidoId == null
                ? 'Tu pedido se registró correctamente.'
                : 'Tu pedido #$pedidoId se registró correctamente.',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ACEPTAR'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } on ApiException catch (error) {
      _mostrarMensaje(error.message);
    } catch (_) {
      _mostrarMensaje('No se pudo enviar el pedido. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _mostrarMensaje(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  String _precio(double precio) =>
      '\$${precio.toStringAsFixed(0)} COP';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('MI CARRITO'),
      ),
      body: AnimatedBuilder(
        animation: CarritoService.instancia,
        builder: (context, _) {
          final carrito = CarritoService.instancia;
          if (carrito.items.isEmpty) {
            return const Center(
              child: Text(
                'Aún no agregas productos.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final item in carrito.items)
                Card(
                  color: const Color(0xFF211111),
                  child: ListTile(
                    title: Text(
                      item.nombre,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      '${_precio(item.precio)} · ${_precio(item.precio * item.cantidad)}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    leading: IconButton(
                      tooltip: 'Quitar una unidad',
                      onPressed: () => carrito.quitar(item.menuId),
                      icon: const Icon(Icons.remove_circle_outline),
                      color: Colors.white,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${item.cantidad}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        IconButton(
                          tooltip: 'Agregar una unidad',
                          onPressed: () {
                            final menuItem = <String, dynamic>{
                              'id': item.menuId,
                              'productos': {
                                'nombre': item.nombre,
                                'precio': item.precio,
                                'imagen': item.imagen,
                              },
                            };
                            carrito.agregar(menuItem);
                          },
                          icon: const Icon(Icons.add_circle_outline),
                          color: Colors.white,
                        ),
                        IconButton(
                          tooltip: 'Eliminar producto',
                          onPressed: () => carrito.eliminar(item.menuId),
                          icon: const Icon(Icons.delete_outline),
                          color: Colors.redAccent,
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                'Total: ${_precio(carrito.total)}',
                textAlign: TextAlign.end,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _enviando ? null : _confirmarPedido,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB71C1C),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    _enviando ? 'ENVIANDO...' : 'CONFIRMAR PEDIDO',
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
