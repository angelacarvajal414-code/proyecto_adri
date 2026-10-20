import 'package:flutter/material.dart';

import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../components/timeline_estado.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'menu.dart';
import 'producto_resenas.dart';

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

  @override
  void initState() {
    super.initState();
    _pedido = Map<String, dynamic>.from(widget.pedido);
    _refrescar();
  }

  Future<void> _refrescar() async {
    final id = _pedido['id'];
    if (id == null || widget.token == null) return;
    setState(() => _cargando = true);
    try {
      final r = await ApiService.get('/api/pedidos/$id', token: widget.token);
      final p = r['pedido'] ?? r['data'] ?? r;
      if (p is Map) setState(() => _pedido = Map<String, dynamic>.from(p));
    } catch (_) {
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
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
              else
                TimelineEstado(estadoActual: estado),
              const Spacer(),
              PrimaryButton(
                label: 'ACTUALIZAR',
                onPressed: _refrescar,
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'VOLVER AL MENÚ',
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Menu(
                        token: widget.token,
                        usuario: widget.usuario,
                      ),
                    ),
                    (r) => false,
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
