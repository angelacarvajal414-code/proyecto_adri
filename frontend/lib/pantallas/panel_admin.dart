import 'package:flutter/material.dart';

import '../components/admin_menu_tile.dart';
import '../components/admin_stat_card.dart';
import '../components/loading_view.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'gestion_menu.dart';
import 'historial_ventas.dart';
import 'iniciosesion.dart';
import 'inventario_resumen.dart';
import 'mesas.dart';
import 'pedidos_resumen.dart';
import 'perfil_admin.dart';
import 'usuarios_admin.dart';

class PanelAdmin extends StatefulWidget {
  const PanelAdmin({super.key, this.token, this.usuario});

  final String? token;
  final Map<String, dynamic>? usuario;

  @override
  State<PanelAdmin> createState() => _PanelAdminState();
}

class _PanelAdminState extends State<PanelAdmin> {
  int? _pedidos;
  int? _usuarios;
  int? _productos;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    if (!mounted) return;
    setState(() => _cargando = true);
    try {
      final results = await Future.wait<Map<String, dynamic>>([
        ApiService.get(ApiRoutes.pedidos).catchError((_) => <String, dynamic>{}),
        ApiService.get(ApiRoutes.usuarios).catchError((_) => <String, dynamic>{}),
        ApiService.get(ApiRoutes.productos).catchError((_) => <String, dynamic>{}),
      ]);
      if (!mounted) return;

      List<dynamic>? asList(Map<String, dynamic> response, String key) {
        final value = response[key] ?? response['data'];
        return value is List ? value : null;
      }
      setState(() {
        _pedidos = asList(results[0], 'pedidos')?.length;
        _usuarios = asList(results[1], 'usuarios')?.length;
        _productos = asList(results[2], 'productos')?.length;
      });
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _go(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final nombre = widget.usuario?['nombre']?.toString() ??
        SessionService.instancia.nombre;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _cargar,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              const ScreenHeader(title: 'PANEL ADMINISTRADOR'),
              Text(
                '¡Hola, $nombre!',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              if (_cargando)
                const LoadingView()
              else
                Row(
                  children: [
                    Expanded(
                      child: AdminStatCard(
                        icon: Icons.receipt_long, // Icono para Pedidos
                        label: 'Pedidos',
                        value: '${_pedidos ?? '—'}',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AdminStatCard(
                        icon: Icons.group, // Icono para Usuarios
                        label: 'Usuarios',
                        value: '${_usuarios ?? '—'}',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AdminStatCard(
                        icon: Icons.shopping_bag_outlined, // Icono para Productos
                        label: 'Productos',
                        value: '${_productos ?? '—'}',
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 20),
              AdminMenuTile(
                icon: Icons.restaurant_menu,
                title: 'Gestión de menú',
                onTap: () => _go(GestionMenu(
                    token: widget.token, usuario: widget.usuario)),
              ),
              AdminMenuTile(
                icon: Icons.inventory_2_outlined,
                title: 'Inventario',
                onTap: () => _go(InventarioResumen(
                    token: widget.token, usuario: widget.usuario)),
              ),
              AdminMenuTile(
                icon: Icons.receipt_long,
                title: 'Pedidos',
                onTap: () => _go(PedidosResumen(
                    token: widget.token, usuario: widget.usuario)),
              ),
              AdminMenuTile(
                icon: Icons.table_bar,
                title: 'Mesas',
                onTap: () => _go(
                    MesasScreen(token: widget.token, usuario: widget.usuario)),
              ),
              AdminMenuTile(
                icon: Icons.people_outline,
                title: 'Usuarios',
                onTap: () => _go(UsuariosAdmin(
                    token: widget.token, usuario: widget.usuario)),
              ),
              AdminMenuTile(
                icon: Icons.bar_chart,
                title: 'Historial de ventas',
                onTap: () => _go(HistorialVentas(
                    token: widget.token, usuario: widget.usuario)),
              ),
              AdminMenuTile(
                icon: Icons.person_outline,
                title: 'Mi perfil',
                onTap: () => _go(
                    PerfilAdmin(token: widget.token, usuario: widget.usuario)),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'CERRAR SESIÓN',
                onPressed: () {
                  SessionService.instancia.clear();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const Iniciosesion()),
                    (r) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}