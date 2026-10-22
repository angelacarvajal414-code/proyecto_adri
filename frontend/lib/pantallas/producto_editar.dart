import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../components/mensaje_app.dart';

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

  bool get _esNuevo => widget.item == null;

  Map<String, dynamic> get _producto {
    final producto = widget.item?['productos'];
    if (producto is Map) return Map<String, dynamic>.from(producto);
    return widget.item ?? {};
  }

  double? _parsePrecio(String valor) {
    var normalizado = valor.trim().replaceAll(RegExp(r'[\s$]'), '');
    if (normalizado.isEmpty) return null;

    final separadores = RegExp(r'[.,]').allMatches(normalizado).toList();
    if (separadores.isEmpty) return double.tryParse(normalizado);

    if (RegExp(r'^\d{1,3}(?:[.,]\d{3})+$').hasMatch(normalizado)) {
      return double.tryParse(normalizado.replaceAll(RegExp(r'[.,]'), ''));
    }

    if (normalizado.contains(',') && normalizado.contains('.')) {
      final ultimaComa = normalizado.lastIndexOf(',');
      final ultimoPunto = normalizado.lastIndexOf('.');
      final separadorDecimal = ultimaComa > ultimoPunto ? ',' : '.';
      final separadorMiles = separadorDecimal == ',' ? '.' : ',';
      normalizado = normalizado
          .replaceAll(separadorMiles, '')
          .replaceFirst(separadorDecimal, '.');
    } else if (normalizado.contains(',')) {
      normalizado = normalizado.replaceFirst(',', '.');
    }

    return double.tryParse(normalizado);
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
      mostrarMensajeApp(context, 'Nombre y precio son obligatorios.');
      return;
    }
    if (stock == null || stock < 0) {
      mostrarMensajeApp(
        context,
        'El stock debe ser un número entero igual o mayor que cero.',
      );
      return;
    }

    setState(() => _guardando = true);
    try {
      final body = {
        'nombre': _nombre.text.trim(),
        'precio': precio,
        'descripcion': _descripcion.text.trim(),
        'disponibilidad': _disponible,
      };
      if (_esNuevo) {
        body['stock'] = stock;
        await ApiService.post(ApiRoutes.productos, body);
      } else {
        final id = int.tryParse(
          (_producto['id_producto'] ??
                      _producto['id'] ??
                      widget.item?['id_producto'] ??
                      widget.item?['id'])
                  ?.toString() ??
              '',
        );
        if (id == null) {
          throw const FormatException(
            'No se encontró un ID válido para actualizar el producto.',
          );
        }
        await ApiService.put(ApiRoutes.producto(id), body);
        await ApiService.put(ApiRoutes.productoStock(id), {'stock': stock});

        final menuId = int.tryParse(widget.item?['id']?.toString() ?? '');
        if (menuId != null) {
          await ApiService.put(ApiRoutes.menuItem(menuId), {
            'disponible': _disponible,
          });
        }
      }
      if (!mounted) return;
      mostrarMensajeApp(
        context,
        _esNuevo ? 'Producto creado.' : 'Producto actualizado.',
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } on FormatException catch (e) {
      if (mounted) {
        mostrarMensajeApp(context, e.message);
      }
    } catch (e) {
      if (mounted) {
        mostrarMensajeApp(context, 'No se pudo guardar el producto: $e');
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
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      _esNuevo ? 'NUEVO PRODUCTO' : 'EDITAR PRODUCTO',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 16),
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
