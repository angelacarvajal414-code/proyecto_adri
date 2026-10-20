import 'package:flutter/foundation.dart';

class AdicionalItem {
  const AdicionalItem({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.cantidad,
  });

  final int id;
  final String nombre;
  final double precio;
  final int cantidad;

  AdicionalItem conCantidad(int c) => AdicionalItem(
        id: id,
        nombre: nombre,
        precio: precio,
        cantidad: c,
      );

  double get subtotal => precio * cantidad;

  Map<String, dynamic> toJson() => {
        'adicional_id': id,
        'nombre': nombre,
        'precio': precio,
        'cantidad': cantidad,
      };
}

class CarritoItem {
  const CarritoItem({
    required this.menuId,
    required this.nombre,
    required this.precio,
    required this.imagen,
    required this.cantidad,
    this.descripcion = '',
    this.adicionales = const [],
  });

  final int menuId;
  final String nombre;
  final double precio;
  final String imagen;
  final int cantidad;
  final String descripcion;
  final List<AdicionalItem> adicionales;

  double get subtotalPlatos => precio * cantidad;
  double get subtotalAdicionales =>
      adicionales.fold(0.0, (s, a) => s + a.subtotal);
  double get subtotal => subtotalPlatos + subtotalAdicionales;

  CarritoItem conCantidad(int nuevaCantidad) => CarritoItem(
        menuId: menuId,
        nombre: nombre,
        precio: precio,
        imagen: imagen,
        cantidad: nuevaCantidad,
        descripcion: descripcion,
        adicionales: adicionales,
      );

  CarritoItem conAdicionales(List<AdicionalItem> ads) => CarritoItem(
        menuId: menuId,
        nombre: nombre,
        precio: precio,
        imagen: imagen,
        cantidad: cantidad,
        descripcion: descripcion,
        adicionales: ads,
      );
}

class CarritoService extends ChangeNotifier {
  CarritoService._();

  static final CarritoService instancia = CarritoService._();

  final Map<int, CarritoItem> _items = {};

  List<CarritoItem> get items => List.unmodifiable(_items.values);

  int get cantidadTotal =>
      _items.values.fold(0, (total, item) => total + item.cantidad);

  double get total =>
      _items.values.fold(0.0, (suma, item) => suma + item.subtotal);

  double get totalPlatos =>
      _items.values.fold(0.0, (suma, item) => suma + item.subtotalPlatos);

  double get totalAdicionales =>
      _items.values.fold(0.0, (suma, item) => suma + item.subtotalAdicionales);

  void agregar(
    Map<String, dynamic> elementoMenu, {
    int cantidad = 1,
    List<AdicionalItem> adicionales = const [],
  }) {
    final menuId = int.tryParse(elementoMenu['id']?.toString() ?? '');
    final productoRaw = elementoMenu['productos'];
    final producto = productoRaw is Map
        ? Map<String, dynamic>.from(productoRaw)
        : null;
    final precio = double.tryParse(producto?['precio']?.toString() ?? '');

    if (menuId == null || producto == null || precio == null) {
      throw const FormatException(
        'El producto recibido no tiene datos válidos.',
      );
    }

    final existente = _items[menuId];
    // Si ya existe y no hay adicionales nuevos, solo suma cantidad
    if (existente != null && adicionales.isEmpty) {
      _items[menuId] = existente.conCantidad(existente.cantidad + cantidad);
    } else if (existente != null && adicionales.isNotEmpty) {
      // Reemplaza adicionales y suma cantidad
      _items[menuId] = existente
          .conCantidad(existente.cantidad + cantidad)
          .conAdicionales(adicionales);
    } else {
      _items[menuId] = CarritoItem(
        menuId: menuId,
        nombre: producto['nombre']?.toString() ?? 'Producto',
        precio: precio,
        imagen: producto['imagen']?.toString() ?? '',
        cantidad: cantidad,
        descripcion: producto['descripcion']?.toString() ??
            elementoMenu['descripcion']?.toString() ??
            '',
        adicionales: adicionales,
      );
    }
    notifyListeners();
  }

  void actualizarAdicionales(int menuId, List<AdicionalItem> ads) {
    final existente = _items[menuId];
    if (existente == null) return;
    _items[menuId] = existente.conAdicionales(ads);
    notifyListeners();
  }

  void quitar(int menuId) {
    final existente = _items[menuId];
    if (existente == null) return;

    if (existente.cantidad == 1) {
      _items.remove(menuId);
    } else {
      _items[menuId] = existente.conCantidad(existente.cantidad - 1);
    }
    notifyListeners();
  }

  void cambiarCantidad(int menuId, int cantidad) {
    final existente = _items[menuId];
    if (existente == null) return;

    if (cantidad <= 0) {
      _items.remove(menuId);
    } else {
      _items[menuId] = existente.conCantidad(cantidad);
    }
    notifyListeners();
  }

  void eliminar(int menuId) {
    if (_items.remove(menuId) != null) notifyListeners();
  }

  void limpiar() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
