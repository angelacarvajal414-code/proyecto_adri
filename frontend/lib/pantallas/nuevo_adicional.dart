import 'package:flutter/material.dart';
import 'dart:typed_data';

import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/adicional_service.dart';
import '../services/api_service.dart';
import '../components/inventario_imagen_picker.dart';
import '../theme/app_theme.dart';

class NuevoAdicional extends StatefulWidget {
  const NuevoAdicional({
    super.key,
    this.token,
    this.adicional,
    this.categoriaId,
  });

  final String? token;
  final Map<String, dynamic>? adicional;
  final int? categoriaId;

  @override
  State<NuevoAdicional> createState() => _NuevoAdicionalState();
}

class _NuevoAdicionalState extends State<NuevoAdicional> {
  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _stockController = TextEditingController(text: '0');

  Uint8List? _imagenBytes;
  String _imagenNombre = 'foto.jpg';
  String? _imagenUrl;
  bool _guardando = false;

  bool get _esEdicion => widget.adicional != null;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      final a = widget.adicional!;
      _nombreController.text = a['nombre']?.toString() ?? '';
      _precioController.text = a['precio']?.toString() ?? '';
      _descripcionController.text = a['descripcion']?.toString() ?? '';
      _stockController.text = a['stock']?.toString() ?? '0';
      _imagenUrl = a['imagen']?.toString();
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _descripcionController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombreController.text.trim();
    final precioTexto = _precioController.text.trim();
    final stock = int.tryParse(_stockController.text.trim());

    if (nombre.isEmpty) {
      mostrarMensajeApp(context, 'El nombre es obligatorio.');
      return;
    }

    final precio = double.tryParse(precioTexto.replaceAll(',', '.'));
    if (precio == null || precio < 0) {
      mostrarMensajeApp(context, 'Ingresa un precio válido.');
      return;
    }
    if (stock == null || stock < 0) {
      mostrarMensajeApp(context, 'Ingresa un stock válido.');
      return;
    }

    setState(() => _guardando = true);

    try {
      if (_esEdicion) {
        final id = int.tryParse(widget.adicional!['id']?.toString() ?? '');
        if (id == null) throw const FormatException('ID inválido');

        await AdicionalService.actualizar(
          id: id,
          nombre: nombre,
          precio: precio,
          descripcion: _descripcionController.text.trim(),
          stock: stock,
          imagenBytes: _imagenBytes,
          imagenNombre: _imagenNombre,
          categoriaId: widget.categoriaId,
        );
      } else {
        await AdicionalService.crear(
          nombre: nombre,
          precio: precio,
          descripcion: _descripcionController.text.trim(),
          stock: stock,
          imagenBytes: _imagenBytes,
          imagenNombre: _imagenNombre,
          categoriaId: widget.categoriaId,
        );
      }

      if (!mounted) return;
      mostrarMensajeApp(
        context,
        _esEdicion ? 'Adicional actualizado.' : 'Adicional creado.',
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (e) {
      if (mounted) {
        mostrarMensajeApp(context, 'No se pudo guardar: $e');
      }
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
                title: _esEdicion ? 'EDITAR ADICIONAL' : 'NUEVO ADICIONAL',
                showBack: true,
              ),
              const SizedBox(height: 20),

              InventarioImagenPicker(
                bytes: _imagenBytes,
                imagenUrl: _imagenUrl,
                onChanged: (v) => setState(() {
                  _imagenBytes = v?.bytes;
                  _imagenNombre = v?.nombre ?? 'foto.jpg';
                  if (v == null) _imagenUrl = null;
                }),
              ),

              // Nombre
              const Text(
                'Nombre',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nombreController,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.redInput(hint: 'Ej. Queso extra'),
              ),
              const SizedBox(height: 16),

              // Precio
              const Text(
                'Precio',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _precioController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.redInput(hint: 'Ej. 2000'),
              ),
              const SizedBox(height: 16),

              // Descripción
              const Text(
                'Descripción (opcional)',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _descripcionController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.redInput(
                  hint: 'Descripción del adicional',
                ),
              ),
              const SizedBox(height: 16),

              // Stock
              const Text(
                'Stock',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.redInput(hint: '0'),
              ),
              const SizedBox(height: 32),

              // Botón Guardar
              ElevatedButton(
                onPressed: _guardando ? null : _guardar,
                style: AppTheme.primaryButtonStyle(height: 54),
                child: Text(
                  _guardando ? 'GUARDANDO...' : 'GUARDAR',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
