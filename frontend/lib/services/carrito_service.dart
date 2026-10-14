import 'package:flutter/foundation.dart';

class CarritoItem {
  const CarritoItem({
    required this.menuId,
    required this.nombre,
    required this.precio,
    required this.imagen,
    required this.cantidad,
  });

  final int menuId;
  final String nombre;
  final double precio;
  final String imagen;
  final int cantidad;

  CarritoItem conCantidad(int nuevaCantidad) => CarritoItem(
    menuId: menuId,
    nombre: nombre,
    precio: precio,
    imagen: imagen,
    cantidad: nuevaCantidad,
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
      _items.values.fold(0, (suma, item) => suma + item.precio * item.cantidad);

  void agregar(Map<String, dynamic> elementoMenu) {
    final menuId = int.tryParse(elementoMenu['id']?.toString() ?? '');
    final productoRaw = elementoMenu['productos'];
    final producto = productoRaw is Map
        ? Map<String, dynamic>.from(productoRaw)
        : null;
    final precio = double.tryParse(producto?['precio']?.toString() ?? '');

    if (menuId == null || producto == null || precio == null) {
      throw const FormatException('El producto recibido no tiene datos válidos.');
    }

    final existente = _items[menuId];
    _items[menuId] = CarritoItem(
      menuId: menuId,
      nombre: producto['nombre']?.toString() ?? 'Producto',
      precio: precio,
      imagen: producto['imagen']?.toString() ?? '',
      cantidad: (existente?.cantidad ?? 0) + 1,
    );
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

  void eliminar(int menuId) {
    if (_items.remove(menuId) != null) notifyListeners();
  }

  void limpiar() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
