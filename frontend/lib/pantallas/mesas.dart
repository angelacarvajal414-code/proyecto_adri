import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/mesa_tile.dart';
import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/mesero_service.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'iniciosesion.dart';
import 'pedidos_mesero.dart';
import 'perfil_mesero.dart';

class MesasScreen extends StatefulWidget {
  const MesasScreen({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<MesasScreen> createState() => _MesasScreenState();
}

class _MesasScreenState extends State<MesasScreen> {
  late Future<List<Map<String, dynamic>>> _mesas;

  @override
  void initState() {
    super.initState();
    _mesas = MeseroService.listarMesas();
  }

  void _recargar() => setState(() => _mesas = MeseroService.listarMesas());

  Future<void> _cambiarEstado(Map<String, dynamic> mesa) async {
    final id = mesa['id'];
    if (id == null) return;
    final actual = mesa['estado']?.toString() ?? 'Libre';
    final elegido = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.cardDark,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Cambiar estado',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            for (final e in MeseroService.estadosMesa)
              ListTile(
                title: Text(e,
                    style: TextStyle(
                      color: e.toLowerCase() == actual.toLowerCase()
                          ? AppColors.primary
                          : Colors.white,
                    )),
                onTap: () => Navigator.pop(ctx, e),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (elegido == null || !mounted) return;
    try {
      await MeseroService.cambiarEstadoMesa(id, elegido);
      if (!mounted) return;
      mostrarMensajeApp(context, 'Mesa → $elegido');
      _recargar();
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo actualizar la mesa.');
    }
  }

  void _cerrarSesion() {
    SessionService.instancia.clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Iniciosesion()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final esMesero = SessionService.instancia.isMesero;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'MESAS',
              showBack: !esMesero,
              trailing: IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PerfilMesero(
                      token: widget.token,
                      usuario: widget.usuario,
                    ),
                  ),
                ),
                icon: const Icon(Icons.person, color: Colors.white70),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _mesas,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudieron cargar las mesas.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
                  }
                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return const EmptyView(message: 'No hay mesas registradas.');
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async => _recargar(),
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final m = list[i];
                        return MesaTile(
                          numero: '${m['numero'] ?? m['id']}',
                          estado: m['estado']?.toString() ?? 'Libre',
                          capacidad: m['capacidad']?.toString(),
                          onTap: () => _cambiarEstado(m),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            if (esMesero)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PedidosMesero(
                            token: widget.token,
                            usuario: widget.usuario,
                          ),
                        ),
                      ),
                      style: AppTheme.primaryButtonStyle(height: 48),
                      child: const Text('VER PEDIDOS'),
                    ),
                    TextButton(
                      onPressed: _cerrarSesion,
                      child: const Text('Cerrar sesión',
                          style: TextStyle(
                              color: Colors.white70,
                              decoration: TextDecoration.underline)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
