import 'package:flutter/material.dart';

import '../components/bottom_nav_cliente.dart';
import '../components/home_destacados.dart';
import '../components/home_hero.dart';
import '../components/home_menu_preview.dart';
import '../components/nav_cliente_actions.dart';
import '../services/carrito_service.dart';
import '../services/menu_cliente_service.dart';
import '../theme/app_theme.dart';
import 'menu.dart';
import 'producto_detalle.dart';

class Home extends StatefulWidget {
  const Home({super.key, this.usuario, this.token});
  final Map<String, dynamic>? usuario;
  final String? token;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  static const _destacados = [
    ('Ajiaco', 'assets/imagenes/ajiaco.jpg'),
    ('Bandeja Paisa', 'assets/imagenes/paisita.jpg'),
    ('Arroz con pollo', 'assets/imagenes/arrozpollo.jpg'),
    ('Pescado frito', 'assets/imagenes/pescadofrito.jpg'),
    ('Pasta', 'assets/imagenes/pasta.jpg'),
    ('Lentejas', 'assets/imagenes/lentejas.jpg'),
  ];

  final _busquedaCtrl = TextEditingController();
  late Future<List<Map<String, dynamic>>> _menu;
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    _menu = MenuClienteService.disponibles();
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  void _abrirMenu() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Menu(usuario: widget.usuario, token: widget.token),
      ),
    );
  }

  void _agregar(Map<String, dynamic> item) {
    try {
      CarritoService.instancia.agregar(item);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('${MenuClienteService.nombre(item)} agregado.'),
        ));
    } on FormatException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.usuario?['nombre']?.toString().trim();
    final saludo = (n == null || n.isEmpty) ? 'Bienvenid@' : 'Hola, $n';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Row(children: [
              AppTheme.logo(height: 58),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('EL RINCÓN DE ADRI',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
              ),
              IconButton(
                onPressed: _abrirMenu,
                icon: const Icon(Icons.restaurant_menu,
                    color: AppColors.primary),
              ),
            ]),
            const SizedBox(height: 20),
            HomeHero(saludo: saludo, onExplorar: _abrirMenu),
            const SizedBox(height: 24),
            const Text('PLATOS DE NUESTRO RINCÓN',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const HomeDestacados(platos: _destacados),
            const SizedBox(height: 24),
            TextField(
              controller: _busquedaCtrl,
              onChanged: (v) => setState(() => _busqueda = v.trim()),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar en el menú',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.primary),
                suffixIcon: _busqueda.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _busquedaCtrl.clear();
                          setState(() => _busqueda = '');
                        },
                        icon: const Icon(Icons.close,
                            color: AppColors.textMuted),
                      ),
                filled: true,
                fillColor: AppColors.cardDark,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(children: [
              const Expanded(
                child: Text('DEL MENÚ ACTUAL',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ),
              TextButton(
                onPressed: _abrirMenu,
                child: const Text('VER TODO',
                    style: TextStyle(color: AppColors.primary)),
              ),
            ]),
            HomeMenuPreview(
              menu: _menu,
              busqueda: _busqueda,
              onRetry: () =>
                  setState(() => _menu = MenuClienteService.disponibles()),
              onTapItem: (item) => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductoDetalle(
                    item: item,
                    token: widget.token,
                    usuario: widget.usuario,
                  ),
                ),
              ),
              onPedir: _agregar,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavCliente(
        currentIndex: 0,
        onTap: (i) => navegarCliente(
          context,
          index: i,
          currentIndex: 0,
          token: widget.token,
          usuario: widget.usuario,
        ),
      ),
    );
  }
}
