import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/mensaje_app.dart';
import '../components/pedido_admin_tile.dart';
import '../components/pedidos_estado_chips.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/pedido_admin_service.dart';
import '../services/pedido_estados.dart';
import '../theme/app_theme.dart';

class PedidosResumen extends StatefulWidget {
  const PedidosResumen({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<PedidosResumen> createState() => _PedidosResumenState();
}

class _PedidosResumenState extends State<PedidosResumen> {
  List<Map<String, dynamic>> _lista = [];
  bool _cargando = true;
  String? _error;
  String? _filtroEstado;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final list = await PedidoAdminService.listarTodos();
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

  List<Map<String, dynamic>> get _filtrados {
    if (_filtroEstado == null) return _lista;
    return _lista
        .where(
          (p) =>
              PedidoEstados.normalizar(p['estado']?.toString()) ==
              _filtroEstado,
        )
        .toList();
  }

  Future<void> _cambiarEstado(Map p, String estado) async {
    final id = p['id'];
    // Optimista en la lista
    setState(() {
      _lista = _lista
          .map((e) => e['id']?.toString() == id.toString()
              ? {...e, 'estado': estado}
              : e)
          .toList();
    });
    try {
      await PedidoAdminService.cambiarEstado(id, estado);
      if (!mounted) return;
      mostrarMensajeApp(
        context,
        'Estado → ${PedidoEstados.etiqueta(estado)}',
      );
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo actualizar.');
    } finally {
      if (mounted) await _cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'TODOS LOS PEDIDOS', showBack: true),
            PedidosEstadoChips(
              selected: _filtroEstado,
              onSelected: (v) => setState(() => _filtroEstado = v),
            ),
            Expanded(child: _cuerpo()),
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
    final filtrados = _filtrados;
    if (filtrados.isEmpty) {
      return EmptyView(
        message: _filtroEstado == null
            ? 'Sin pedidos.'
            : 'No hay pedidos en “${PedidoEstados.etiqueta(_filtroEstado)}”.',
      );
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _cargar,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filtrados.length,
        itemBuilder: (_, i) {
          final p = filtrados[i];
          return PedidoAdminTile(
            pedido: p,
            onAvanzar: (s) => _cambiarEstado(p, s),
          );
        },
      ),
    );
  }
}
