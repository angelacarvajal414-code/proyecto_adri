import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/adicional_service.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'nuevo_adicional.dart';

class GestionAdicionales extends StatefulWidget {
  const GestionAdicionales({
    super.key,
    this.token,
    this.usuario,
    this.categoriaId,
    this.categoriaNombre,
  });

  final String? token;
  final Map<String, dynamic>? usuario;
  final int? categoriaId;
  final String? categoriaNombre;

  @override
  State<GestionAdicionales> createState() => _GestionAdicionalesState();
}

class _GestionAdicionalesState extends State<GestionAdicionales> {
  late Future<List<Map<String, dynamic>>> _lista;

  @override
  void initState() {
    super.initState();
    _recargar();
  }

  void _recargar() {
    setState(() {
      _lista = AdicionalService.listar(categoriaId: widget.categoriaId);
    });
  }

  Future<void> _nuevo() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NuevoAdicional(
          token: widget.token,
          categoriaId: widget.categoriaId,
        ),
      ),
    );
    if (ok == true) _recargar();
  }

  Future<void> _editar(Map<String, dynamic> item) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NuevoAdicional(
          token: widget.token,
          adicional: item,
          categoriaId: widget.categoriaId,
        ),
      ),
    );
    if (ok == true) _recargar();
  }

  Future<void> _eliminar(Map<String, dynamic> item) async {
    final id = int.tryParse(item['id']?.toString() ?? '');
    if (id == null) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text(
          'Eliminar adicional',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '¿Eliminar “${item['nombre']}”?',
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

    if (confirmar != true) return;

    try {
      await AdicionalService.eliminar(id); // Asegúrate de tener este método
      if (!mounted) return;
      mostrarMensajeApp(context, 'Adicional eliminado.');
      _recargar();
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo eliminar.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final titulo = widget.categoriaNombre != null
        ? 'ADICIONALES · ${widget.categoriaNombre!.toUpperCase()}'
        : 'GESTIÓN DE ADICIONALES';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: titulo,
              showBack: true,
              trailing: IconButton(
                onPressed: _nuevo,
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Extras que el cliente puede agregar a los productos.',
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _lista,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudieron cargar los adicionales.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
                  }

                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return EmptyView(
                      message:
                          'No hay adicionales.\nToca el + para crear el primero.',
                    );
                  }

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async => _recargar(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final a = list[i];
                        final precio =
                            double.tryParse(a['precio']?.toString() ?? '') ?? 0;

                        return Card(
                          color: AppColors.cardDark,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child:
                                  a['imagen'] != null &&
                                      a['imagen'].toString().isNotEmpty
                                  ? Image.network(
                                      a['imagen'].toString(),
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                                Icons.fastfood,
                                                color: Colors.white54,
                                              ),
                                    )
                                  : const Icon(
                                      Icons.fastfood,
                                      color: Colors.white54,
                                      size: 40,
                                    ),
                            ),
                            title: Text(
                              a['nombre']?.toString() ?? 'Sin nombre',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '+\$${precio.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.orangeAccent,
                              ),
                            ),
                            trailing: PopupMenuButton<String>(
                              icon: const Icon(
                                Icons.more_vert,
                                color: Colors.white70,
                              ),
                              color: AppColors.cardDark,
                              onSelected: (value) {
                                if (value == 'editar') _editar(a);
                                if (value == 'eliminar') _eliminar(a);
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'editar',
                                  child: Text(
                                    'Editar',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'eliminar',
                                  child: Text(
                                    'Eliminar',
                                    style: TextStyle(color: Colors.redAccent),
                                  ),
                                ),
                              ],
                            ),
                            onTap: () => _editar(a),
                          ),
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
