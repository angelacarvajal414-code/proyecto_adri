import 'package:flutter/material.dart';

import '../components/bottom_nav_cliente.dart';
import '../components/carrito_item_card.dart';
import '../components/carrito_resumen.dart';
import '../components/empty_view.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/carrito_service.dart';
import '../theme/app_theme.dart';
import 'menu.dart';
import 'pedido_confirmado.dart';
import 'pedidos.dart';
import 'perfilcliente.dart';
import 'registro.dart';

class Carrito extends StatefulWidget {
  const Carrito({super.key, required this.token, this.usuario});

  final String? token;
  final Map<String, dynamic>? usuario;

  @override
  State<Carrito> createState() => _CarritoState();
}

class _CarritoState extends State<Carrito> {
  bool _enviando = false;
  String? _errorStock;
  String _mesaSeleccionada = 'Mesa 4';

  final List<String> _mesas = const [
    'Mesa 1', 'Mesa 2', 'Mesa 3', 'Mesa 4', 'Mesa 5', 'Mesa 6',
  ];

  Future<void> _confirmarPedido() async {
    final token = widget.token;
    final carrito = CarritoService.instancia;
    if (token == null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const Registro()));
      return;
    }
    if (carrito.items.isEmpty || _enviando) return;

    setState(() {
      _enviando = true;
      _errorStock = null;
    });
    try {
      final respuesta = await ApiService.post(
        '/api/pedidos/',
        {
          'productos': carrito.items
              .map(
                (item) => {
                  'menu_id': item.menuId,
                  'cantidad': item.cantidad,
                  'adicionales':
                      item.adicionales.map((a) => a.toJson()).toList(),
                },
              )
              .toList(),
          'mesa': _mesaSeleccionada,
        },
        token: token,
      );
      if (!mounted) return;
      carrito.limpiar();
      final pedidoRaw = respuesta['pedido'];
      final pedido = pedidoRaw is Map
          ? Map<String, dynamic>.from(pedidoRaw)
          : <String, dynamic>{
              'id': respuesta['id'] ?? '—',
              'estado': 'Preparando',
              'total': 0,
              'mesa': _mesaSeleccionada,
              'fecha': DateTime.now().toIso8601String(),
            };
      if (!pedido.containsKey('mesa')) {
        pedido['mesa'] = _mesaSeleccionada.replaceAll('Mesa ', '');
      }
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => PedidoConfirmado(
            pedido: pedido,
            token: widget.token,
            usuario: widget.usuario,
          ),
        ),
        (route) => false,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      final msg = error.message.toLowerCase();
      if (msg.contains('stock') || msg.contains('insuficiente')) {
        setState(() => _errorStock = error.message);
      } else {
        _msg(error.message);
      }
    } catch (_) {
      _msg('No se pudo enviar el pedido. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _msg(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  void _onNav(int index) {
    switch (index) {
      case 0:
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                Menu(usuario: widget.usuario, token: widget.token),
          ),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => Pedidos(token: widget.token)),
        );
        break;
      case 4:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Perfilcliente(
              usuario: widget.usuario,
              token: widget.token,
            ),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: CarritoService.instancia,
          builder: (context, _) {
            final carrito = CarritoService.instancia;
            return Column(
              children: [
                const ScreenHeader(title: 'CARRITO'),
                Expanded(
                  child: carrito.items.isEmpty
                      ? const EmptyView(message: 'Aún no agregas productos.')
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          children: [
                            for (final item in carrito.items)
                              CarritoItemCard(
                                item: item,
                                onIncrement: () =>
                                    carrito.cambiarCantidad(item.menuId, item.cantidad + 1),
                                onDecrement: () =>
                                    carrito.cambiarCantidad(item.menuId, item.cantidad - 1),
                                onRemove: () => carrito.eliminar(item.menuId),
                              ),
                          ],
                        ),
                ),
                if (carrito.items.isNotEmpty)
                  CarritoResumen(
                    total: carrito.total,
                    mesaSeleccionada: _mesaSeleccionada,
                    mesas: _mesas,
                    onMesaChanged: (v) => setState(() => _mesaSeleccionada = v),
                    onConfirmar: _confirmarPedido,
                    enviando: _enviando,
                    errorStock: _errorStock,
                  ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavCliente(currentIndex: 2, onTap: _onNav),
    );
  }
}
