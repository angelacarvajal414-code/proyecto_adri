import 'package:flutter/material.dart';

import '../components/cantidad_selector.dart';
import '../components/primary_button.dart';
import '../components/producto_detalle_header.dart';
import '../components/screen_header.dart';
import '../services/carrito_service.dart';
import '../theme/app_theme.dart';
import 'adicionales.dart';
import 'carrito.dart';
import 'registro.dart';

class ProductoDetalle extends StatefulWidget {
  const ProductoDetalle({
    super.key,
    required this.item,
    this.token,
    this.usuario,
  });
  final Map<String, dynamic> item;
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<ProductoDetalle> createState() => _ProductoDetalleState();
}

class _ProductoDetalleState extends State<ProductoDetalle> {
  int _cantidad = 1;

  Map<String, dynamic>? get _producto {
    final p = widget.item['productos'];
    if (p is Map) return Map<String, dynamic>.from(p);
    return widget.item;
  }

  String get _nombre => _producto?['nombre']?.toString() ?? 'Producto';
  String get _descripcion => _producto?['descripcion']?.toString() ?? '';
  double get _precio =>
      double.tryParse(_producto?['precio']?.toString() ?? '') ?? 0;
  String? get _imagen => _producto?['imagen']?.toString();
  int get _stock =>
      int.tryParse(
        (widget.item['stock'] ?? _producto?['stock'] ?? '10').toString(),
      ) ??
      10;
  bool get _disponible {
    final d = widget.item['disponible'] ?? _producto?['disponible'];
    if (d is bool) return d;
    return true;
  }

  void _irCarrito() {
    if (widget.token == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const Registro()),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Carrito(
          token: widget.token,
          usuario: widget.usuario,
        ),
      ),
    );
  }

  void _agregar() {
    if (widget.token == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const Registro()),
      );
      return;
    }
    try {
      CarritoService.instancia.agregar(widget.item, cantidad: _cantidad);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$_nombre agregado al carrito.')),
      );
    } on FormatException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'DETALLE',
              showBack: true,
              trailing: IconButton(
                tooltip: 'Ir al carrito',
                onPressed: _irCarrito,
                icon: const Icon(
                  Icons.shopping_cart_outlined,
                  color: Colors.white70,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProductoDetalleHeader(
                      nombre: _nombre,
                      precio: '\$${_precio.toStringAsFixed(0)} COP',
                      descripcion: _descripcion,
                      imagen: _imagen,
                      disponible: _disponible,
                      stock: _stock,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Cantidad',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CantidadSelector(
                      cantidad: _cantidad,
                      max: _stock > 0 ? _stock : 1,
                      onChanged: (v) => setState(() => _cantidad = v),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => Adicionales(
                              item: widget.item,
                              cantidad: _cantidad,
                              token: widget.token,
                              usuario: widget.usuario,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'Personalizar adicionales →',
                        style: TextStyle(
                          color: Colors.white,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: 'AGREGAR AL CARRITO',
                      onPressed: _disponible ? _agregar : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
