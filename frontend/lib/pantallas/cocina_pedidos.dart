import 'dart:async';

import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/pedido_card.dart';
import '../components/screen_header.dart';
import '../services/cocina_service.dart';
import '../services/pedido_estados.dart';
import '../services/realtime_service.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'cocina_pedido_detalle.dart';
import 'iniciosesion.dart';
import 'perfil_cocina.dart';

class CocinaPedidos extends StatefulWidget {
  const CocinaPedidos({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<CocinaPedidos> createState() => _CocinaPedidosState();
}

class _CocinaPedidosState extends State<CocinaPedidos> {
  List<Map<String, dynamic>> _lista = [];
  bool _cargando = true;
  String? _error;
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    RealtimeService.instancia.conectar();
    _sub = RealtimeService.instancia.onPedido.listen((_) => _cargar());
    _cargar();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _cargar() async {
    if (!mounted) return;
    setState(() {
      _cargando = _lista.isEmpty;
      _error = null;
    });
    try {
      final list = await CocinaService.cola();
      if (!mounted) return;
      setState(() {
        _lista = list;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _cargando = false;
      });
    }
  }

  Future<void> _abrirDetalle(Map<String, dynamic> p) async {
    final result = await Navigator.push<Map>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CocinaPedidoDetalle(pedidoId: p['id'], pedidoInicial: p),
      ),
    );
    if (!mounted) return;
    if (result != null && result['ok'] == true) {
      final id = result['id'];
      final estado = result['estado']?.toString();
      if (id != null && estado != null) {
        final n = PedidoEstados.normalizar(estado);
        if (PedidoEstados.esCancelado(n) ||
            n == PedidoEstados.listo ||
            PedidoEstados.esFinal(n)) {
          setState(() {
            _lista = _lista
                .where((e) => e['id']?.toString() != id.toString())
                .toList();
          });
        } else {
          setState(() {
            _lista = _lista
                .map(
                  (e) => e['id']?.toString() == id.toString()
                      ? {...e, 'estado': n}
                      : e,
                )
                .toList();
          });
        }
      }
    }
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'COCINA · EN PRODUCCIÓN',
              trailing: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PerfilCocina(
                        token: widget.token,
                        usuario: widget.usuario,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.person, color: Colors.white70),
              ),
            ),
            Expanded(child: _cuerpo()),
            TextButton(
              onPressed: () async {
                await SessionService.instancia.clear();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Iniciosesion()),
                  (_) => false,
                );
              },
              child: const Text(
                'Cerrar sesión',
                style: TextStyle(
                  color: Colors.white70,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cuerpo() {
    if (_cargando && _lista.isEmpty) return const LoadingView();
    if (_error != null && _lista.isEmpty) {
      return ErrorView(
        message: 'No se pudieron cargar los pedidos.',
        detail: _error,
        onRetry: _cargar,
      );
    }
    if (_lista.isEmpty) {
      return const EmptyView(message: 'No hay pedidos en cocina.');
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _cargar,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _lista.length,
        itemBuilder: (_, i) {
          final p = _lista[i];
          return PedidoCard(
            id: p['id'],
            estado: PedidoEstados.etiqueta(p['estado']?.toString()),
            total: p['total'],
            mesa: CocinaService.mesaDe(p),
            actions: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _abrirDetalle(p),
                style: AppTheme.primaryButtonStyle(height: 40),
                child: const Text(
                  'DETALLE PEDIDO',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
