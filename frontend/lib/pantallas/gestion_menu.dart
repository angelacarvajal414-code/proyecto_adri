import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/gestion_menu_item_card.dart';
import '../components/loading_view.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/menu_admin_service.dart';
import '../theme/app_theme.dart';
import 'producto_editar.dart';

class GestionMenu extends StatefulWidget {
  const GestionMenu({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<GestionMenu> createState() => _GestionMenuState();
}

class _GestionMenuState extends State<GestionMenu> {
  late Future<List<Map<String, dynamic>>> _items;
  bool _sincronizando = false;

  @override
  void initState() {
    super.initState();
    _items = MenuAdminService.listarMenu();
  }

  void _recargar() {
    final future = MenuAdminService.listarMenu();
    setState(() {
      _items = future;
    });
  }

  Future<void> _recargarAsync() async {
    _recargar();
    try {
      await _items;
    } catch (_) {}
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _eliminar(Map<String, dynamic> item) async {
    final menuId = int.tryParse(item['id']?.toString() ?? '');
    if (menuId == null) {
      _snack('No se encontró el ID del menú.');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Quitar del menú',
            style: TextStyle(color: Colors.white)),
        content: Text(
          '¿Quitar ${MenuAdminService.nombre(item)} del menú?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('CANCELAR')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('QUITAR',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final msg = await MenuAdminService.quitarDelMenu(menuId);
      if (!mounted) return;
      await _recargarAsync();
      if (mounted) _snack(msg);
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    } catch (e) {
      if (mounted) _snack('Error: $e');
    }
  }

  Future<void> _sincronizar() async {
    setState(() => _sincronizando = true);
    try {
      final msg = await MenuAdminService.sincronizarProductos();
      if (!mounted) return;
      await _recargarAsync();
      if (mounted) _snack(msg);
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    } catch (e) {
      if (mounted) _snack('No se pudo sincronizar: $e');
    } finally {
      if (mounted) setState(() => _sincronizando = false);
    }
  }

  Future<void> _abrirEditar([Map<String, dynamic>? item]) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductoEditar(
          item: item,
          token: widget.token,
          usuario: widget.usuario,
        ),
      ),
    );
    if (ok == true && mounted) await _recargarAsync();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'GESTIÓN DE MENÚ',
              showBack: true,
              trailing: IconButton(
                onPressed: () => _abrirEditar(),
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _sincronizando ? null : _sincronizar,
                  style: AppTheme.primaryButtonStyle(height: 46),
                  icon: _sincronizando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.playlist_add),
                  label: Text(_sincronizando
                      ? 'SINCRONIZANDO...'
                      : 'SINCRONIZAR PRODUCTOS'),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _items,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudo cargar el menú.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
                  }
                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return const EmptyView(message: 'Sin productos en el menú.');
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _recargarAsync,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final item = list[i];
                        return GestionMenuItemCard(
                          nombre: MenuAdminService.nombre(item),
                          precio: MenuAdminService.precio(item),
                          imagen: MenuAdminService.imagen(item),
                          onDelete: () => _eliminar(item),
                          onEdit: () => _abrirEditar(item),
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
}
