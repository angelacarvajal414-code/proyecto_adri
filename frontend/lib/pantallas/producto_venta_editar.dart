import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../components/confirmar_eliminar_dialog.dart';
import '../components/inventario_imagen_picker.dart';
import '../components/mensaje_app.dart';
import '../components/producto_venta_form_fields.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/producto_venta_actions.dart';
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
  bool _busy = false;
  Uint8List? _imagenBytes;
  String _imagenNombre = 'foto.jpg';
  String? _imagenUrl;
  bool _quitarRemota = false;

  bool get _esNuevo => widget.item == null;

  @override
  void initState() {
    super.initState();
    final p = widget.item?['productos'];
    final map = p is Map
        ? Map<String, dynamic>.from(p)
        : (widget.item ?? <String, dynamic>{});
    _nombre = TextEditingController(text: map['nombre']?.toString() ?? '');
    _precio = TextEditingController(text: map['precio']?.toString() ?? '');
    _descripcion =
        TextEditingController(text: map['descripcion']?.toString() ?? '');
    _stock = TextEditingController(
      text: (map['stock'] ?? widget.item?['stock'] ?? '10').toString(),
    );
    _visibleMenu = widget.item == null
        ? true
        : ProductoVentaService.visibleEnMenu(widget.item!);
    _imagenUrl = ProductoVentaService.imagen(widget.item ?? {});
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
    final precio =
        double.tryParse(_precio.text.trim().replaceAll(',', '.'));
    final stock = int.tryParse(_stock.text.trim());
    if (_nombre.text.trim().isEmpty || precio == null || precio < 0) {
      mostrarMensajeApp(context, 'Nombre y precio son obligatorios.');
      return;
    }
    if (stock == null || stock < 0) {
      mostrarMensajeApp(context, 'Stock debe ser un entero ≥ 0.');
      return;
    }
    setState(() => _busy = true);
    try {
      final msg = await ProductoVentaActions.guardar(
        esNuevo: _esNuevo,
        item: widget.item,
        nombre: _nombre.text.trim(),
        precio: precio,
        descripcion: _descripcion.text.trim(),
        stock: stock,
        visibleMenu: _visibleMenu,
        imagenBytes: _imagenBytes,
        imagenNombre: _imagenNombre,
      );
      if (!mounted) return;
      mostrarMensajeApp(context, msg);
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (e) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo guardar: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _eliminar() async {
    if (_esNuevo || widget.item == null) return;
    final ok = await confirmarEliminar(
      context,
      titulo: 'Eliminar producto',
      mensaje: 'Se quitará del menú de venta. ¿Continuar?',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final msg = await ProductoVentaActions.eliminar(widget.item!);
      if (!mounted) return;
      mostrarMensajeApp(context, msg);
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (e) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo eliminar: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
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
                onChanged: (v) => setState(() {
                  if (v == null) {
                    _imagenBytes = null;
                    _quitarRemota = true;
                  } else {
                    _imagenBytes = v.bytes;
                    _imagenNombre = v.nombre;
                    _quitarRemota = false;
                  }
                }),
              ),
              ProductoVentaFormFields(
                nombre: _nombre,
                precio: _precio,
                descripcion: _descripcion,
                stock: _stock,
              ),
              if (!_esNuevo)
                SwitchListTile(
                  value: _visibleMenu,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _visibleMenu = v),
                  activeThumbColor: AppColors.primary,
                  title: const Text(
                    'Visible en el menú',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _busy ? null : _guardar,
                style: AppTheme.primaryButtonStyle(height: 54),
                child: Text(_busy ? '...' : 'GUARDAR'),
              ),
              if (!_esNuevo) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _busy ? null : _eliminar,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('ELIMINAR PRODUCTO'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
