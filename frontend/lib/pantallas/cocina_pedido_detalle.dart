import 'package:flutter/material.dart';
import '../components/loading_view.dart';
import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/cocina_service.dart';
import '../services/pedido_estados.dart';
import '../theme/app_theme.dart';
class CocinaPedidoDetalle extends StatefulWidget {
  const CocinaPedidoDetalle({
    super.key,
    required this.pedidoId,
    this.pedidoInicial,
  });
  final dynamic pedidoId;
  final Map<String, dynamic>? pedidoInicial;
  @override
  State<CocinaPedidoDetalle> createState() => _CocinaPedidoDetalleState();
}
class _CocinaPedidoDetalleState extends State<CocinaPedidoDetalle> {
  Map<String, dynamic>? _pedido;
  bool _cargando = true;
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _pedido = widget.pedidoInicial;
    _cargar();
  }
  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final p = await CocinaService.detalle(widget.pedidoId);
      if (mounted) setState(() => _pedido = p);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo cargar el detalle.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }
  Future<void> _accion(Future<void> Function() fn, String okMsg) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await fn();
      if (!mounted) return;
      mostrarMensajeApp(context, okMsg);
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo actualizar.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final p = _pedido ?? {};
    final estado = PedidoEstados.normalizar(p['estado']?.toString());
    final items = CocinaService.itemsDe(p);
    final puedeAceptar = estado == PedidoEstados.pendiente;
    final puedeListo = estado == PedidoEstados.preparando;
    final puedeDenegar = estado == PedidoEstados.pendiente ||
        estado == PedidoEstados.preparando;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'DETALLE PEDIDO', showBack: true),
            if (_cargando)
              const Expanded(child: LoadingView())
            else if (_error != null)
              Expanded(
                child: Center(
                  child: Text(_error!,
                      style: const TextStyle(color: Colors.orangeAccent)),
                ),
              )
            else
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Pedido #${p['id'] ?? widget.pedidoId}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Mesa ${CocinaService.mesaDe(p) ?? '—'} · '
                      '\$${p['total'] ?? 0}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      estado == PedidoEstados.preparando
                          ? 'Pedido aceptado y en preparación'
                          : estado,
                      style: const TextStyle(
                        color: Colors.orangeAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Ítems',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (items.isEmpty)
                      const Text(
                        'Sin detalle de productos.',
                        style: TextStyle(color: Colors.white54),
                      )
                    else
                      ...items.map((it) {
                        final cant = CocinaService.cantidadItem(it);
                        final nom = CocinaService.nombreItem(it);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            '• $cant × $nom',
                            style: const TextStyle(color: Colors.white),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (puedeAceptar)
                    ElevatedButton(
                      onPressed: _busy
                          ? null
                          : () => _accion(
                                () => CocinaService.aceptar(widget.pedidoId),
                                'Pedido aceptado y en preparación',
                              ),
                      style: AppTheme.primaryButtonStyle(height: 48),
                      child: const Text('ACEPTAR'),
                    ),
                  if (puedeListo) ...[
                    if (puedeAceptar) const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _busy
                          ? null
                          : () => _accion(
                                () =>
                                    CocinaService.marcarListo(widget.pedidoId),
                                'Pedido listo. El mesero puede retirarlo.',
                              ),
                      style: AppTheme.primaryButtonStyle(height: 48),
                      child: const Text('LISTO'),
                    ),
                  ],
                  if (puedeDenegar) ...[
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () => _accion(
                                () => CocinaService.denegar(widget.pedidoId),
                                'Pedido denegado / cancelado.',
                              ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: const Text('DENEGAR'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
