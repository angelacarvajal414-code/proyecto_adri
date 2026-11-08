import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/screen_header.dart';
import '../components/usuario_admin_tile.dart';
import '../components/usuarios_rol_chips.dart';
import '../services/usuario_admin_service.dart';
import '../theme/app_theme.dart';
import 'usuario_editar.dart';

class UsuariosAdmin extends StatefulWidget {
  const UsuariosAdmin({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<UsuariosAdmin> createState() => _UsuariosAdminState();
}

class _UsuariosAdminState extends State<UsuariosAdmin> {
  late Future<List<Map<String, dynamic>>> _usuarios;
  String? _filtroRol; // null = Todos

  @override
  void initState() {
    super.initState();
    _usuarios = UsuarioAdminService.listar();
  }

  void _recargar() {
    final f = UsuarioAdminService.listar();
    setState(() {
      _usuarios = f;
    });
  }

  List<Map<String, dynamic>> _filtrar(List<Map<String, dynamic>> list) {
    if (_filtroRol == null) return list;
    final objetivo = UsuarioAdminService.normalizarRol(_filtroRol);
    return list
        .where(
          (u) =>
              UsuarioAdminService.normalizarRol(u['rol']?.toString()) ==
              objetivo,
        )
        .toList();
  }

  Future<void> _abrirEditar([Map<String, dynamic>? u]) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => UsuarioEditar(usuario: u, token: widget.token),
      ),
    );
    if (ok == true) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'USUARIOS',
              showBack: true,
              trailing: IconButton(
                onPressed: () => _abrirEditar(),
                icon: const Icon(Icons.person_add, color: Colors.white),
              ),
            ),
            UsuariosRolChips(
              selected: _filtroRol,
              onSelected: (v) => setState(() => _filtroRol = v),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _usuarios,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudieron cargar los usuarios.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
                  }
                  final filtrados = _filtrar(snap.data ?? []);
                  if (filtrados.isEmpty) {
                    return EmptyView(
                      message: _filtroRol == null
                          ? 'No hay usuarios.'
                          : 'No hay usuarios con rol “$_filtroRol”.',
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      _recargar();
                      try {
                        await _usuarios;
                      } catch (_) {}
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtrados.length,
                      itemBuilder: (_, i) {
                        final u = filtrados[i];
                        return UsuarioAdminTile(
                          nombre: u['nombre']?.toString() ?? '—',
                          correo: u['correo']?.toString() ?? '',
                          rol: UsuarioAdminService.normalizarRol(
                            u['rol']?.toString(),
                          ),
                          onEdit: () => _abrirEditar(u),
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
