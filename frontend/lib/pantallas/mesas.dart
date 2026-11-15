import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/mesa_estado_sheet.dart';
import '../components/mesa_tile.dart';
import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/mesero_service.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';

class MesasScreen extends StatefulWidget {
  const MesasScreen({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<MesasScreen> createState() => _MesasScreenState();
}

class _MesasScreenState extends State<MesasScreen> {
  late Future<List<Map<String, dynamic>>> _mesas;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _mesas = MeseroService.listarMesas();
  }

  Future<void> _recargar() async {
    final f = MeseroService.listarMesas();
    setState(() => _mesas = f);
    try {
      await f;
    } catch (_) {}
  }

  Future<void> _agregarMesa() async {
    final numero = await mostrarDialogoNumeroMesa(context);
    if (numero == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await MeseroService.crearMesa(numero);
      if (!mounted) return;
      await _recargar();
      mostrarMensajeApp(context, 'Mesa $numero añadida.');
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (e) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo añadir: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cambiarEstado(Map<String, dynamic> mesa) async {
    final id = mesa['id'];
    if (id == null) return;
    final actual = mesa['estado']?.toString() ?? 'Libre';
    final elegido = await mostrarSelectorEstadoMesa(context, actual);
    if (elegido == null || !mounted) return;
    try {
      await MeseroService.cambiarEstadoMesa(id, elegido);
      if (!mounted) return;
      mostrarMensajeApp(context, 'Mesa → $elegido');
      await _recargar();
    } on ApiException catch (e) {
      if (mounted) {
        mostrarMensajeApp(context, e.message);
        await _recargar();
      }
    } catch (_) {
      if (mounted) {
        mostrarMensajeApp(context, 'No se pudo confirmar; actualizando lista…');
        await _recargar();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final esAdmin = SessionService.instancia.isAdmin;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'MESAS', showBack: true),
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
                    return const EmptyView(
                        message: 'No hay mesas registradas.');
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _recargar,
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final cols = c.maxWidth >= 700
                            ? 4
                            : c.maxWidth >= 480
                                ? 3
                                : 2;
                        return GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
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
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: esAdmin
          ? FloatingActionButton.extended(
              onPressed: _busy ? null : _agregarMesa,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: Text(_busy ? '...' : 'AÑADIR MESA'),
            )
          : null,
    );
  }
}
