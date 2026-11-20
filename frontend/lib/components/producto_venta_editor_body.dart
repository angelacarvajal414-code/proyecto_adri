import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'categoria_producto_dropdown.dart';
import 'inventario_imagen_picker.dart';
import 'producto_venta_form_fields.dart';
import '../theme/app_theme.dart';

class ProductoVentaEditorBody extends StatelessWidget {
  const ProductoVentaEditorBody({
    super.key,
    required this.esNuevo,
    required this.nombre,
    required this.precio,
    required this.descripcion,
    required this.stock,
    required this.categorias,
    required this.cargandoCats,
    required this.categoriaId,
    required this.onCategoria,
    required this.imagenBytes,
    required this.imagenUrl,
    required this.onImagen,
    required this.visibleMenu,
    required this.onVisible,
    required this.busy,
    required this.onGuardar,
    required this.onEliminar,
  });

  final bool esNuevo;
  final TextEditingController nombre;
  final TextEditingController precio;
  final TextEditingController descripcion;
  final TextEditingController stock;
  final List<Map<String, dynamic>> categorias;
  final bool cargandoCats;
  final int? categoriaId;
  final ValueChanged<int?> onCategoria;
  final Uint8List? imagenBytes;
  final String? imagenUrl;
  final ValueChanged<({Uint8List bytes, String nombre})?> onImagen;
  final bool visibleMenu;
  final ValueChanged<bool> onVisible;
  final bool busy;
  final VoidCallback onGuardar;
  final VoidCallback onEliminar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InventarioImagenPicker(
          bytes: imagenBytes,
          imagenUrl: imagenUrl,
          onChanged: onImagen,
        ),
        ProductoVentaFormFields(
          nombre: nombre,
          precio: precio,
          descripcion: descripcion,
          stock: stock,
        ),
        CategoriaProductoDropdown(
          categorias: categorias,
          loading: cargandoCats,
          value: categoriaId,
          onChanged: onCategoria,
        ),
        if (!esNuevo)
          SwitchListTile(
            value: visibleMenu,
            onChanged: busy ? null : onVisible,
            activeThumbColor: AppColors.primary,
            title: const Text(
              'Visible en el menú',
              style: TextStyle(color: Colors.white),
            ),
          ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: busy ? null : onGuardar,
          style: AppTheme.primaryButtonStyle(height: 54),
          child: Text(busy ? '...' : 'GUARDAR'),
        ),
        if (!esNuevo) ...[
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: busy ? null : onEliminar,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,
              side: const BorderSide(color: Colors.redAccent),
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('ELIMINAR PRODUCTO'),
          ),
        ],
      ],
    );
  }
}
