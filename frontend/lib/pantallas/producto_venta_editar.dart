import 'package:flutter/material.dart';

import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/producto_admin_service.dart';
import '../services/producto_venta_service.dart';
import '../theme/app_theme.dart';

class ProductoVentaEditar extends StatefulWidget {
  const ProductoVentaEditar({super.key, this.item, this.token});
  final Map<String, dynamic>? item;
  final String? token;
  @override
  State<ProductoVentaEditar> createState() => _ProductoVentaEditarState();
}

class _ProductoVentaEditarState extends State<ProductoVentaEditar> {
  late final TextEditingController _nombre;
  late final TextEditingController _precio;
  late final TextEditingController _descripcion;
  late final TextEditingController _stock;
  bool _visibleMenu = true;
  bool _guardando = false;
  bool get _esNuevo => widget.item == null;

  Map<String, dynamic> get _producto {
    final p = widget.item?['productos'];
    if (p is Map) return Map<String, dynamic>.from(p);
    return widget.item ?? {};
  }

  @override
  void initState() {
    super.initState();
    final p = _producto;
    _nombre = TextEditingController(text: p['nombre']?.toString() ?? '');
    _precio = TextEditingController(text: p['precio']?.toString() ?? '');
    _descripcion =
        TextEditingController(text: p['descripcion']?.toString() ?? '');
    _stock = TextEditingController(
      text: (p['stock'] ?? widget.item?['stock'] ?? '10').toString(),
    );
    _visibleMenu = widget.item == null
        ? true
        : ProductoVentaService.visibleEnMenu(widget.item!);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    _descripcion.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final precio = double.tryParse(
      _precio.text.trim().replaceAll(',', '.'),
    );
    final stock = int.tryParse(_stock.text.trim());
    if (_nombre.text.trim().isEmpty || precio == null || precio < 0) {
      mostrarMensajeApp(context, 'Nombre y precio son obligatorios.');
      return;
    }
    if (stock == null || stock < 0) {
      mostrarMensajeApp(context, 'Stock debe ser un entero ≥ 0.');
      return;
    }
    setState(() => _guardando = true);
    try {
      if (_esNuevo) {
        await ProductoAdminService.crear(
          nombre: _nombre.text.trim(),
          precio: precio,
          descripcion: _descripcion.text.trim(),
          stock: stock,
          disponible: true,
        );
        // Crear y vincular al menú queda en sincronizar o se puede
        // hacer al listar productos; el admin usa Gestión de menú.
        mostrarMensajeApp(
          context,
          'Producto creado. Usa Gestión de menú → Sincronizar si no aparece.',
        );
      } else {
        final pid = ProductoVentaService.productoId(widget.item!);
        final mid = ProductoVentaService.menuId(widget.item!);
        if (pid == null) throw const FormatException('ID inválido');
        await ProductoVentaService.actualizarProducto(
          productoId: pid,
          nombre: _nombre.text.trim(),
          precio: precio,
          descripcion: _descripcion.text.trim(),
          stock: stock,
          disponibleProducto: true,
          menuId: mid,
          visibleEnMenu: _visibleMenu,
        );
        mostrarMensajeApp(context, 'Producto actualizado.');
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (e) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo guardar: $e');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenHeader(
                title: _esNuevo ? 'NUEVO PRODUCTO' : 'EDITAR PRODUCTO',
                showBack: true,
              ),
              const SizedBox(height: 16),
              _campo('Nombre', _nombre),
              _campo('Precio', _precio, tipo: TextInputType.number),
              _campo('Descripción', _descripcion, maxLines: 3),
              _campo('Stock', _stock, tipo: TextInputType.number),
              if (!_esNuevo)
                SwitchListTile(
                  value: _visibleMenu,
                  onChanged: (v) => setState(() => _visibleMenu = v),
                  activeThumbColor: AppColors.primary,
                  title: const Text(
                    'Visible en el menú',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: const Text(
                    'Si está desactivado, el cliente no lo verá.',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _guardando ? null : _guardar,
                style: AppTheme.primaryButtonStyle(height: 54),
                child: Text(_guardando ? 'GUARDANDO...' : 'GUARDAR'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campo(
    String label,
    TextEditingController c, {
    TextInputType tipo = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            keyboardType: tipo,
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white),
            decoration: AppTheme.redInput(),
          ),
        ],
      ),
    );
  }
}
