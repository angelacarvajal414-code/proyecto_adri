import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../components/inventario_imagen_picker.dart';
import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/menu_admin_service.dart';
import '../services/producto_admin_service.dart';
import '../theme/app_theme.dart';
class ProductoEditar extends StatefulWidget {
  const ProductoEditar({super.key, this.item, this.token, this.usuario});
  final Map<String, dynamic>? item;
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<ProductoEditar> createState() => _ProductoEditarState();
}
class _ProductoEditarState extends State<ProductoEditar> {
  late final TextEditingController _nombre;
  late final TextEditingController _precio;
  late final TextEditingController _descripcion;
  late final TextEditingController _stock;
  bool _disponible = true;
  bool _guardando = false;
  Uint8List? _imagenBytes;
  String _imagenNombre = 'foto.jpg';
  String? _imagenUrl;
  bool _quitarRemota = false;
  bool get _esNuevo => widget.item == null;
  Map<String, dynamic> get _producto {
    final p = widget.item?['productos'];
    if (p is Map) return Map<String, dynamic>.from(p);
    return widget.item ?? {};
  }
  double? _parsePrecio(String valor) {
    var n = valor.trim().replaceAll(RegExp(r'[\s$]'), '');
    if (n.isEmpty) return null;
    if (n.contains(',') && !n.contains('.')) n = n.replaceFirst(',', '.');
    return double.tryParse(n.replaceAll(',', ''));
  }
  @override
  void initState() {
    super.initState();
    final p = _producto;
    _nombre = TextEditingController(text: p['nombre']?.toString() ?? '');
    _precio = TextEditingController(text: p['precio']?.toString() ?? '');
    _descripcion = TextEditingController(
      text: p['descripcion']?.toString() ?? '',
    );
    _stock = TextEditingController(
      text: (widget.item?['stock'] ?? p['stock'] ?? '10').toString(),
    );
    final d =
        widget.item?['disponible'] ?? p['disponibilidad'] ?? p['disponible'];
    _disponible = d is bool ? d : true;
    _imagenUrl = MenuAdminService.imagen(widget.item ?? p);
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
    final precio = _parsePrecio(_precio.text);
    final stock = int.tryParse(_stock.text.trim());
    if (_nombre.text.trim().isEmpty || precio == null || precio < 0) {
      mostrarMensajeApp(context, 'Nombre y precio obligatorios.'); return;
    }
    if (stock == null || stock < 0) {
      mostrarMensajeApp(context, 'Stock debe ser entero ≥ 0.'); return;
    }
    setState(() => _guardando = true);
    try {
      if (_esNuevo) {
        await ProductoAdminService.crear(
          nombre: _nombre.text.trim(),
          precio: precio,
          descripcion: _descripcion.text.trim(),
          stock: stock,
          disponible: _disponible,
          imagenBytes: _imagenBytes,
          imagenNombre: _imagenNombre,
        );
      } else {
        final id = MenuAdminService.productoId(_producto) ??
            MenuAdminService.productoId(widget.item ?? {});
        if (id == null) throw const FormatException('ID inválido');
        final menuId = int.tryParse(widget.item?['id']?.toString() ?? '');
        await ProductoAdminService.actualizar(
          id: id,
          nombre: _nombre.text.trim(),
          precio: precio,
          descripcion: _descripcion.text.trim(),
          stock: stock,
          disponible: _disponible,
          menuId: menuId,
          imagenBytes: _imagenBytes,
          imagenNombre: _imagenNombre,
        );
      }
      if (!mounted) return;
      mostrarMensajeApp(
        context,
        _esNuevo ? 'Producto creado.' : 'Producto actualizado.',
      );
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
              InventarioImagenPicker(
                bytes: _imagenBytes,
                imagenUrl: _quitarRemota ? null : _imagenUrl,
                onChanged: (data) {
                  setState(() {
                    if (data == null) {
                      _imagenBytes = null;
                      _quitarRemota = true;
                    } else {
                      _imagenBytes = data.bytes;
                      _imagenNombre = data.nombre;
                      _quitarRemota = false;
                    }
                  });
                },
              ),
              _campo('Nombre', _nombre),
              _campo('Precio', _precio, tipo: TextInputType.number),
              _campo('Descripción', _descripcion, maxLines: 3),
              _campo('Stock', _stock, tipo: TextInputType.number),
              SwitchListTile(
                value: _disponible,
                onChanged: (v) => setState(() => _disponible = v),
                activeThumbColor: AppColors.primary,
                title: const Text(
                  'Disponible',
                  style: TextStyle(color: Colors.white),
                ),
              ),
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
  Widget _campo(String label, TextEditingController c,
      {TextInputType tipo = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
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
