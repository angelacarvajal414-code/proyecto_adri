import 'package:flutter/material.dart';

import '../components/admin_menu_tile.dart';
import '../components/admin_stat_card.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/admin_service.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'categorias_admin.dart';
import 'gestion_menu.dart';
import 'gestion_productos.dart';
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
  dynamic _resumen;
  Object? _error;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    if (!mounted) return;
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final r = await AdminService.cargarResumen();
      if (!mounted) return;
      setState(() => _resumen = r);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _go(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final nombre =
        widget.usuario?['nombre']?.toString() ??
        SessionService.instancia.nombre;
    final t = widget.token;
    final u = widget.usuario;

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
              else if (_error != null)
                ErrorView(
                  message: 'No se pudo cargar el resumen.',
                  detail: '$_error',
                  onRetry: _cargar,
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: AdminStatCard(
                        icon: Icons.receipt_long,
                        label: 'Pedidos',
                        value: '${_resumen?.pedidos ?? '—'}',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AdminStatCard(
                        icon: Icons.group,
                        label: 'Usuarios',
                        value: '${_resumen?.usuarios ?? '—'}',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AdminStatCard(
                        icon: Icons.shopping_bag_outlined,
                        label: 'Productos',
                        value: '${_resumen?.productos ?? '—'}',
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 20),
              AdminMenuTile(
                icon: Icons.restaurant_menu,
                title: 'Gestión de menú',
                onTap: () => _go(GestionMenu(token: t, usuario: u)),
              ),
              AdminMenuTile(
                icon: Icons.fastfood_outlined,
                title: 'Gestión de productos',
                onTap: () => _go(GestionProductos(token: t, usuario: u)),
              ),
              AdminMenuTile(
                icon: Icons.inventory_2_outlined,
                title: 'Inventario (insumos)',
                onTap: () => _go(InventarioResumen(token: t, usuario: u)),
              ),
              AdminMenuTile(
                icon: Icons.category_outlined,
                title: 'Categorías',
                onTap: () => _go(CategoriasAdmin(token: t, usuario: u)),
              ),
              AdminMenuTile(
                icon: Icons.receipt_long,
                title: 'Pedidos',
                onTap: () => _go(PedidosResumen(token: t, usuario: u)),
              ),
              AdminMenuTile(
                icon: Icons.table_bar,
                title: 'Mesas',
                onTap: () => _go(MesasScreen(token: t, usuario: u)),
              ),
              AdminMenuTile(
                icon: Icons.people_outline,
                title: 'Usuarios',
                onTap: () => _go(UsuariosAdmin(token: t, usuario: u)),
              ),
              AdminMenuTile(
                icon: Icons.bar_chart,
                title: 'Historial de ventas',
                onTap: () => _go(HistorialVentas(token: t, usuario: u)),
              ),
              AdminMenuTile(
                icon: Icons.person_outline,
                title: 'Mi perfil',
                onTap: () => _go(PerfilAdmin(token: t, usuario: u)),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'CERRAR SESIÓN',
                onPressed: () async {
                  await SessionService.instancia.clear();
                  if (!context.mounted) return;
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
