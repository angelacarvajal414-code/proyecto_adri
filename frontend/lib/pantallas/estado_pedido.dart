import 'package:flutter/material.dart';

import '../components/primary_button.dart';
import '../components/order_delay_chatbox.dart';
import '../components/screen_header.dart';
import '../components/timeline_estado.dart';
import '../services/api_service.dart';
import '../services/pedido_cliente_service.dart';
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

  Future<void> _abrirChatRetraso() async {
    final userId = widget.usuario?['id'] ?? SessionService.instancia.userId;
    final orderId = _pedido['id'];
    if (userId == null || orderId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo identificar el pedido o usuario.'),
        ),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (_) => OrderDelayChatbox(orderId: orderId, userId: userId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = _pedido['estado']?.toString() ?? 'Preparando';
    final mesa = _pedido['mesas'] is Map
        ? (_pedido['mesas'] as Map)['numero']
        : _pedido['mesa'];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'ESTADO DEL PEDIDO', showBack: true),
              const SizedBox(height: 12),
              Text(
                'Pedido #${_pedido['id'] ?? '—'}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Mesa ${mesa ?? '—'} · \$${_pedido['total'] ?? 0}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              if (_cargando)
                const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              else if (_error != null)
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.orangeAccent),
                )
              else
                TimelineEstado(estadoActual: estado),
              const Spacer(),
              PrimaryButton(
                label: 'REPORTAR RETRASO',
                onPressed: _abrirChatRetraso,
              ),
              const SizedBox(height: 10),
              PrimaryButton(label: 'ACTUALIZAR', onPressed: _refrescar),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'VOLVER AL MENÚ',
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          Menu(token: widget.token, usuario: widget.usuario),
                    ),
                    (_) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
