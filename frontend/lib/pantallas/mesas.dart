import 'package:flutter/material.dart';

import '../components/confirmar_eliminar_dialog.dart';
import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/mesa_estado_sheet.dart';
import '../components/mesas_grid.dart';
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
  List<Map<String, dynamic>> _lista = [];
  bool _cargando = true;
  String? _error;
  bool _busy = false;

  bool get _esAdmin => SessionService.instancia.isAdmin;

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
      final list = await MeseroService.listarMesas();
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

  Future<void> _agregarMesa() async {
    final numero = await mostrarDialogoNumeroMesa(context);
    if (numero == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await MeseroService.crearMesa(numero);
      if (!mounted) return;
      mostrarMensajeApp(context, 'Mesa $numero añadida.');
      await _cargar();
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (e) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo añadir: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _eliminarMesa(Map<String, dynamic> mesa) async {
    final id = mesa['id'];
    final numero = mesa['numero'] ?? id;
    if (id == null || _busy) return;
    final ok = await confirmarEliminar(
      context,
      titulo: 'Eliminar mesa',
      mensaje: '¿Eliminar la Mesa $numero? Esta acción no se puede deshacer.',
    );
    if (!ok || !mounted) return;
    setState(() {
      _lista =
          _lista.where((m) => m['id']?.toString() != id.toString()).toList();
      _busy = true;
    });
    try {
      await MeseroService.eliminarMesa(id);
      if (mounted) mostrarMensajeApp(context, 'Mesa $numero eliminada.');
    } on ApiException catch (e) {
      if (mounted) {
        mostrarMensajeApp(context, e.message);
        await _cargar();
      }
    } catch (_) {
      if (mounted) {
        mostrarMensajeApp(context, 'No se pudo eliminar la mesa.');
        await _cargar();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cambiarEstado(Map<String, dynamic> mesa) async {
    final id = mesa['id'];
    if (id == null || _busy) return;
    final actual = mesa['estado']?.toString() ?? 'Libre';
    final elegido = await mostrarSelectorEstadoMesa(
      context,
      actual,
      puedeEliminar: _esAdmin,
    );
    if (elegido == null || !mounted) return;
    if (elegido == kAccionEliminarMesa) {
      await _eliminarMesa(mesa);
      return;
    }
    setState(() {
      _lista = _lista
          .map((m) => m['id']?.toString() == id.toString()
              ? {...m, 'estado': elegido}
              : m)
          .toList();
      _busy = true;
    });
    try {
      await MeseroService.cambiarEstadoMesa(id, elegido);
      if (mounted) mostrarMensajeApp(context, 'Mesa → $elegido');
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) {
        mostrarMensajeApp(
          context,
          'Cambio enviado. Si no se ve, desliza para actualizar.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _cargar();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'MESAS', showBack: true),
            Expanded(child: _cuerpo()),
          ],
        ),
      ),
      floatingActionButton: _esAdmin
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

  Widget _cuerpo() {
    if (_cargando && _lista.isEmpty) return const LoadingView();
    if (_error != null && _lista.isEmpty) {
      return ErrorView(
        message: 'No se pudieron cargar las mesas.',
        detail: _error,
        onRetry: _cargar,
      );
    }
    if (_lista.isEmpty) {
      return const EmptyView(message: 'No hay mesas registradas.');
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _cargar,
      child: MesasGrid(
        mesas: _lista,
        onTapMesa: (m) {
          if (!_busy) _cambiarEstado(m);
        },
      ),
    );
  }
}
