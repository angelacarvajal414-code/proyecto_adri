import 'package:flutter/material.dart';

import '../components/categoria_tile.dart';
import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/categoria_service.dart';
import '../theme/app_theme.dart';
import 'categoria_editar.dart';
import 'gestion_adicionales.dart';

class CategoriasAdmin extends StatefulWidget {
  const CategoriasAdmin({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<CategoriasAdmin> createState() => _CategoriasAdminState();
}

class _CategoriasAdminState extends State<CategoriasAdmin> {
  late Future<List<Map<String, dynamic>>> _categorias;
  String? _filtroTipo;

  @override
  void initState() {
    super.initState();
    _categorias = CategoriaService.listar();
  }

  void _recargar() {
    final f = CategoriaService.listar();
    setState(() => _categorias = f);
  }

  List<Map<String, dynamic>> _filtrar(List<Map<String, dynamic>> list) {
    if (_filtroTipo == null) return list;
    return list
        .where((c) => CategoriaService.tipoDe(c) == _filtroTipo)
        .toList();
  }

  Future<void> _abrirEditar([Map<String, dynamic>? cat]) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoriaEditar(categoria: cat, token: widget.token),
      ),
    );
    if (ok == true) _recargar();
  }

  void _abrirCategoria(Map<String, dynamic> cat) {
    if (CategoriaService.tipoDe(cat) != CategoriaService.tipoAdicionales) {
      _abrirEditar(cat);
      return;
    }
    final id = CategoriaService.idDe(cat);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GestionAdicionales(
          token: widget.token,
          usuario: widget.usuario,
          categoriaId: id,
          categoriaNombre: CategoriaService.nombreDe(cat),
        ),
      ),
    );
  }

  Future<void> _eliminar(Map<String, dynamic> cat) async {
    final id = CategoriaService.idDe(cat);
    if (id == null) {
      mostrarMensajeApp(context, 'ID de categoría inválido.');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text(
          'Eliminar categoría',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '¿Eliminar “${CategoriaService.nombreDe(cat)}”?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'ELIMINAR',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await CategoriaService.eliminar(id);
      if (!mounted) return;
      mostrarMensajeApp(context, 'Categoría eliminada.');
      _recargar();
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (e) {
      if (mounted) {
        mostrarMensajeApp(context, 'No se pudo eliminar: $e');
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
            ScreenHeader(
              title: 'CATEGORÍAS',
              showBack: true,
              trailing: IconButton(
                onPressed: () => _abrirEditar(),
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip('Todas', null),
                    _chip('Productos', CategoriaService.tipoProductos),
                    _chip('Adicionales', CategoriaService.tipoAdicionales),
                    _chip('Insumos', CategoriaService.tipoInsumos),
                  ],
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _categorias,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudieron cargar las categorías.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
                  }
                  final list = _filtrar(snap.data ?? []);
                  if (list.isEmpty) {
                    return const EmptyView(message: 'No hay categorías.');
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      _recargar();
                      try {
                        await _categorias;
                      } catch (_) {}
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final c = list[i];
                        return CategoriaTile(
                          categoria: c,
                          onEdit: () => _abrirEditar(c),
                          onDelete: () => _eliminar(c),
                          onTap: () => _abrirCategoria(c),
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
    );
  }

  Widget _chip(String label, String? value) {
    final sel = _filtroTipo == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: sel,
        onSelected: (_) => setState(() => _filtroTipo = value),
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(color: sel ? Colors.white : Colors.white70),
        backgroundColor: AppColors.cardDark,
        checkmarkColor: Colors.white,
      ),
    );
  }
}
