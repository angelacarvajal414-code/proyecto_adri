import 'package:flutter/material.dart';

import '../components/bottom_nav_cliente.dart';
import '../components/carrito_item_card.dart';
import '../components/carrito_resumen.dart';
import '../components/empty_view.dart';
import '../components/nav_cliente_actions.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/carrito_service.dart';
import '../services/mesa_cliente_service.dart';
import '../services/pedido_cliente_service.dart';
import '../theme/app_theme.dart';
import 'pedido_confirmado.dart';
import 'registro.dart';

class Carrito extends StatefulWidget {
  const Carrito({super.key, required this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<Carrito> createState() => _CarritoState();
}

class _CarritoState extends State<Carrito> {
  static const int _idx = 2;
  bool _enviando = false;
  String? _errorStock;
  bool _cargandoMesas = true;
  String? _errorMesas;
  List<Map<String, dynamic>> _mesas = [];
  String? _mesaSeleccionada;

  @override
  void initState() {
    super.initState();
    _cargarMesas();
  }

  Future<void> _cargarMesas() async {
    setState(() {
      _cargandoMesas = true;
      _errorMesas = null;
    });
    try {
      final mesas = await MesaClienteService.disponibles();
      if (!mounted) return;
      setState(() {
        _mesas = mesas;
        final ids = _mesas
            .map((m) => m['id']?.toString())
            .whereType<String>()
            .where((id) => id.isNotEmpty);
        if (!ids.contains(_mesaSeleccionada)) {
          _mesaSeleccionada = ids.isEmpty ? null : ids.first;
        }
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorMesas = e.message);
    } catch (_) {
      if (mounted) setState(() => _errorMesas = 'No se pudieron cargar mesas.');
    } finally {
      if (mounted) setState(() => _cargandoMesas = false);
    }
  }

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
    final mesaId = _mesaSeleccionada;
    if (mesaId == null) {
      _msg('Selecciona una mesa disponible.');
      return;
    }
    setState(() {
      _enviando = true;
      _errorStock = null;
    });
    try {
      final pedido = await PedidoClienteService.crear(
        items: carrito.items,
        mesaId: mesaId,
      );
      if (!mounted) return;
      carrito.limpiar();
      pedido.putIfAbsent(
        'mesa',
      () => MesaClienteService.numeroDe(_mesas, mesaId),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => PedidoConfirmado(
            pedido: pedido,
            token: widget.token,
            usuario: widget.usuario,
          ),
        ),
        (_) => false,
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
      _msg('No se pudo enviar el pedido.');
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
                                onIncrement: () => carrito.cambiarCantidad(
                                    item.menuId, item.cantidad + 1),
                                onDecrement: () => carrito.cambiarCantidad(
                                    item.menuId, item.cantidad - 1),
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
                    cargandoMesas: _cargandoMesas,
                    errorMesas: _errorMesas,
                    onReintentarMesas: _cargarMesas,
                    onMesaChanged: (id) =>
                        setState(() => _mesaSeleccionada = id),
                    onConfirmar: _confirmarPedido,
                    enviando: _enviando,
                    errorStock: _errorStock,
                  ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavCliente(
        currentIndex: _idx,
        onTap: (i) => navegarCliente(
          context,
          index: i,
          currentIndex: _idx,
          token: widget.token,
          usuario: widget.usuario,
        ),
      ),
    );
  }
}
