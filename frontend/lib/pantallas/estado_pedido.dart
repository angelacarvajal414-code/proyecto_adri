import 'package:flutter/material.dart';
import '../components/estado_pedido_acciones.dart';
import '../components/order_delay_chatbox.dart';
import '../components/screen_header.dart';
import '../components/timeline_estado.dart';
import '../services/api_service.dart';
import '../services/pedido_cliente_service.dart';
import '../services/pedido_estados.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'menu.dart';
class EstadoPedido extends StatefulWidget {
  const EstadoPedido({
    super.key,
    required this.pedido,
    this.token,
    this.usuario,
  });
  final Map<String, dynamic> pedido;
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<EstadoPedido> createState() => _EstadoPedidoState();
}
class _EstadoPedidoState extends State<EstadoPedido> {
  late Map<String, dynamic> _pedido;
  bool _cargando = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _pedido = Map<String, dynamic>.from(widget.pedido);
    _refrescar();
  }
  Future<void> _refrescar() async {
    final id = _pedido['id'];
    if (id == null) return;
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final p = await PedidoClienteService.detalle(id);
      if (mounted) setState(() => _pedido = p);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo actualizar.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }
  Future<void> _cancelar() async {
    final id = _pedido['id'];
    if (id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Cancelar pedido',
            style: TextStyle(color: Colors.white)),
        content: const Text('¿Cancelar este pedido?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('NO')),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
              child: const Text('SÍ',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final p = await PedidoClienteService.cancelar(id);
      if (mounted) {
        setState(() =>
            _pedido = {..._pedido, ...p, 'estado': PedidoEstados.cancelado});
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo cancelar.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }
  Future<void> _abrirChatRetraso() async {
    final userId = widget.usuario?['id'] ?? SessionService.instancia.userId;
    final orderId = _pedido['id'];
    if (userId == null || orderId == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (_) => OrderDelayChatbox(orderId: orderId, userId: userId),
    );
  }
  void _volverMenu() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => Menu(token: widget.token, usuario: widget.usuario),
      ),
      (_) => false,
    );
  }
  @override
  Widget build(BuildContext context) {
    final estado = PedidoEstados.normalizar(_pedido['estado']?.toString());
    final mesa = _pedido['mesas'] is Map
        ? (_pedido['mesas'] as Map)['numero']
        : _pedido['mesa'];
    final finalizado = PedidoEstados.esFinal(estado);
    final puedeCancelar = PedidoEstados.esPendiente(estado);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: ScreenHeader(title: 'ESTADO DEL PEDIDO', showBack: true),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Pedido #${_pedido['id'] ?? '—'}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mesa ${mesa ?? '—'} · \$${_pedido['total'] ?? 0}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      PedidoEstados.mensajeCliente(estado),
                      textAlign: TextAlign.center,
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    if (_cargando)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    else if (_error != null)
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.orangeAccent),
                      )
                    else
                      TimelineEstado(estadoActual: estado),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: EstadoPedidoAcciones(
                puedeCancelar: puedeCancelar,
                finalizado: finalizado,
                cargando: _cargando,
                onCancelar: _cancelar,
                onReportar: _abrirChatRetraso,
                onActualizar: _refrescar,
                onVolver: _volverMenu,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
