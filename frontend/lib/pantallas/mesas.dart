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
  bool _agregandoMesa = false;

  @override
  void initState() {
    super.initState();
    _mesas = MeseroService.listarMesas();
  }

  void _recargar() => setState(() => _mesas = MeseroService.listarMesas());

  Future<void> _agregarMesa() async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final numero = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Añadir mesa', style: TextStyle(color: Colors.white)),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Número de mesa',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white38),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.primary),
              ),
            ),
            validator: (value) {
              final parsed = int.tryParse(value?.trim() ?? '');
              if (parsed == null || parsed <= 0) {
                return 'Ingresa un número entero mayor que cero.';
              }
              return null;
            },
            onFieldSubmitted: (_) {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, int.parse(controller.text.trim()));
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, int.parse(controller.text.trim()));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('AÑADIR'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (numero == null || !mounted) return;
    setState(() => _agregandoMesa = true);
    try {
      await MeseroService.crearMesa(numero);
      if (!mounted) return;
      _recargar();
      mostrarMensajeApp(context, 'Mesa $numero añadida correctamente.');
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (e) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo añadir la mesa: $e');
    } finally {
      if (mounted) setState(() => _agregandoMesa = false);
    }
  }

  Future<void> _completarVeinteMesas() async {
    setState(() => _agregandoMesa = true);
    try {
      var existentes = await _mesas;
      if (!mounted) return;
      if (existentes.length >= 20) {
        mostrarMensajeApp(
          context,
          'Ya hay ${existentes.length} mesas registradas.',
        );
        return;
      }

      var numeros = existentes
          .map((mesa) => int.tryParse(mesa['numero']?.toString() ?? ''))
          .whereType<int>()
          .toSet();
      var candidato = 1;

      while (existentes.length < 20) {
        while (numeros.contains(candidato)) {
          candidato++;
        }

        try {
          await MeseroService.crearMesa(candidato);
          numeros.add(candidato);
          existentes = [
            ...existentes,
            {'numero': candidato},
          ];
        } on ApiException catch (error) {
          if (error.statusCode != 409) rethrow;
          existentes = await MeseroService.listarMesas();
          numeros = existentes
              .map((mesa) => int.tryParse(mesa['numero']?.toString() ?? ''))
              .whereType<int>()
              .toSet();
        }
        candidato++;
      }

      if (!mounted) return;
      _recargar();
      mostrarMensajeApp(context, 'Ya tienes 20 mesas registradas.');
    } on ApiException catch (error) {
      if (mounted) mostrarMensajeApp(context, error.message);
    } catch (error) {
      if (mounted) {
        mostrarMensajeApp(context, 'No se pudieron crear las mesas: $error');
      }
    } finally {
      if (mounted) setState(() => _agregandoMesa = false);
    }
  }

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
              child: Text(
                'Cambiar estado',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            for (final e in MeseroService.estadosMesa)
              ListTile(
                title: Text(
                  e,
                  style: TextStyle(
                    color: e.toLowerCase() == actual.toLowerCase()
                        ? AppColors.primary
                        : Colors.white,
                  ),
                ),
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
            if (SessionService.instancia.isAdmin)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _agregandoMesa ? null : _completarVeinteMesas,
                    icon: _agregandoMesa
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.grid_view),
                    label: Text(
                      _agregandoMesa
                          ? 'CREANDO MESAS...'
                          : 'COMPLETAR 20 MESAS',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.primary),
                    ),
                  ),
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
                    return const EmptyView(
                      message: 'No hay mesas registradas.',
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async => _recargar(),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final columnas = constraints.maxWidth >= 1000
                            ? 5
                            : constraints.maxWidth >= 700
                            ? 4
                            : constraints.maxWidth >= 480
                            ? 3
                            : 2;
                        return GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columnas,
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
          ],
        ),
      ),
      floatingActionButton: SessionService.instancia.isAdmin
          ? FloatingActionButton.extended(
              onPressed: _agregandoMesa ? null : _agregarMesa,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: _agregandoMesa
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.add),
              label: Text(_agregandoMesa ? 'AÑADIENDO...' : 'AÑADIR MESA'),
            )
          : null,
    );
  }
}
