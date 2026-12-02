import 'api_service.dart';

class MenuAdminService {
  static Map? _productoAnidado(Map item) {
    final producto = item['productos'];
    if (producto is Map) return producto;
    if (producto is List) {
      for (final entry in producto) {
        if (entry is Map) return entry;
      }
    }
    return null;
  }

  static dynamic _campoProducto(Map item, String campo) {
    return _productoAnidado(item)?[campo] ?? item[campo];
  }

  static bool? _valorBooleano(dynamic valor) {
    if (valor is bool) return valor;
    if (valor is num) {
      if (valor == 1) return true;
      if (valor == 0) return false;
    }
    if (valor is String) {
      switch (valor.trim().toLowerCase()) {
        case 'true':
        case '1':
          return true;
        case 'false':
        case '0':
          return false;
      }
    }
    return null;
  }

  static int? _idProductoAnidado(Map item) {
    final producto = _productoAnidado(item);
    final id = producto?['id_producto'] ?? producto?['id'];
    return int.tryParse(id?.toString() ?? '');
  }

  static int? _idProductoDeFilaMenu(Map item) {
    final idAnidado = _idProductoAnidado(item);
    if (idAnidado != null) return idAnidado;
    final id = item['producto_id'] ?? item['id_producto'];
    return int.tryParse(id?.toString() ?? '');
  }

  static int? productoId(Map item) {
    final idAnidado = _idProductoAnidado(item);
    if (idAnidado != null) return idAnidado;
    final id = item['id_producto'] ?? item['producto_id'] ?? item['id'];
    return int.tryParse(id?.toString() ?? '');
  }

  static String nombre(Map m) {
    final valor = _campoProducto(m, 'nombre')?.toString();
    return valor == null || valor.trim().isEmpty ? 'Producto' : valor;
  }

  static String precio(Map m) {
    final anidado = _productoAnidado(m);
    final valor = anidado?['precio'] ?? m['precio'];
    final n = double.tryParse(valor?.toString() ?? '');
    return n == null ? '—' : '\$${n.toStringAsFixed(0)}';
  }

  static String? imagen(Map m) {
    final valor = _campoProducto(m, 'imagen');
    return valor?.toString();
  }

  static bool _estaActivo(Map e) => _valorBooleano(e['disponible']) != false;

  /// Solo ítems activos del menú (oculta soft-delete).
  static Future<List<Map<String, dynamic>>> listarMenu() async {
    final respuesta = await ApiService.get(ApiRoutes.menu);
    final datos =
        respuesta['menu'] ?? respuesta['data'] ?? respuesta['productos'];
    if (datos is! List) {
      throw const FormatException('La respuesta del menú no es válida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where(_estaActivo)
        .toList();
  }

  static Future<String> quitarDelMenu(int menuId) async {
    final r = await ApiService.delete(ApiRoutes.menuItem(menuId));
    final msg = r['mensaje']?.toString();
    if (msg != null && msg.isNotEmpty) return msg;
    return 'Se quitó del menú.';
  }

  /// Read-only diagnóstico de las condiciones del endpoint del menú cliente.
  ///
  /// No cambia los productos ni el menú; incluye los motivos por los que cada
  /// producto no cumpliría los filtros de /api/menu/disponibles.
  static Future<List<Map<String, dynamic>>> diagnosticarMenuDisponible() async {
    final respuestaProductos = await ApiService.get(ApiRoutes.productos);
    final datosProductos =
        respuestaProductos['productos'] ?? respuestaProductos['data'];
    if (datosProductos is! List) {
      throw const FormatException('La respuesta de productos no es válida.');
    }

    final respuestaMenu = await ApiService.get(ApiRoutes.menu);
    final datosMenu =
        respuestaMenu['menu'] ??
        respuestaMenu['data'] ??
        respuestaMenu['productos'];
    if (datosMenu is! List) {
      throw const FormatException('La respuesta del menú no es válida.');
    }

    final menuPorProducto = <int, List<Map<String, dynamic>>>{};
    for (final item in datosMenu.whereType<Map>()) {
      final menuItem = Map<String, dynamic>.from(item);
      final idProducto = _idProductoDeFilaMenu(menuItem);
      if (idProducto == null) continue;
      menuPorProducto.putIfAbsent(idProducto, () => []).add(menuItem);
    }

    final diagnostico = <Map<String, dynamic>>[];
    for (final item in datosProductos.whereType<Map>()) {
      final producto = Map<String, dynamic>.from(item);
      final idProducto = productoId(producto);
      if (idProducto == null) continue;
      final filasMenu = menuPorProducto[idProducto] ?? const [];
      if (filasMenu.isEmpty) {
        diagnostico.add(_diagnosticoProducto(producto, null, idProducto));
      } else {
        for (final menuItem in filasMenu) {
          diagnostico.add(_diagnosticoProducto(producto, menuItem, idProducto));
        }
      }
    }
    return diagnostico;
  }

  static Map<String, dynamic> _diagnosticoProducto(
    Map<String, dynamic> producto,
    Map<String, dynamic>? menuItem,
    int idProducto,
  ) {
    final esInsumo = _campoProducto(producto, 'es_insumo');
    final disponibilidad = _campoProducto(producto, 'disponibilidad');
    final stock = num.tryParse(
      _campoProducto(producto, 'stock')?.toString() ?? '',
    );
    final menuDisponible = menuItem?['disponible'];
    final motivos = <String>[];

    if (menuItem == null) {
      motivos.add('sin_fila_menu');
    } else if (menuDisponible != true) {
      motivos.add('menu_disponible_no_es_true');
    }
    if (esInsumo != false) motivos.add('producto_es_insumo_no_es_false');
    if (disponibilidad != true) {
      motivos.add('producto_disponibilidad_no_es_true');
    }
    if (stock == null || stock <= 0) {
      motivos.add('stock_no_es_mayor_que_cero');
    }

    return {
      'id_producto': idProducto,
      'nombre': nombre(producto),
      'id_menu': menuItem?['id'],
      'menu_disponible': menuDisponible,
      'es_insumo': esInsumo,
      'disponibilidad': disponibilidad,
      'stock': stock,
      'visible_cliente': motivos.isEmpty,
      'motivos': motivos,
    };
  }

  /// Agrega al menú solo productos que NUNCA han tenido fila en menu.
  /// No reactiva los que el admin quitó (disponible=false).
  static Future<String> sincronizarProductos() async {
    final respuesta = await ApiService.get(ApiRoutes.productos);
    final datos = respuesta['productos'] ?? respuesta['data'];
    if (datos is! List) {
      throw const FormatException('La respuesta de productos no es válida.');
    }

    final respuestaMenu = await ApiService.get(ApiRoutes.menu);
    final rawMenu =
        respuestaMenu['menu'] ??
        respuestaMenu['data'] ??
        respuestaMenu['productos'];
    if (rawMenu is! List) {
      throw const FormatException('La respuesta del menú no es válida.');
    }

    final menuPorProducto = <int, List<Map<String, dynamic>>>{};
    for (final item in rawMenu.whereType<Map>()) {
      final menuItem = Map<String, dynamic>.from(item);
      final pid = _idProductoDeFilaMenu(menuItem);
      if (pid != null) {
        menuPorProducto.putIfAbsent(pid, () => []).add(menuItem);
      }
    }

    final productos = datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where(
          (producto) =>
              _valorBooleano(_campoProducto(producto, 'es_insumo')) != true,
        )
        .toList();

    if (productos.isEmpty) {
      return 'No hay productos registrados.';
    }

    var agregados = 0;
    var yaActivos = 0;
    var omitidos = 0;
    var errores = 0;

    for (final producto in productos) {
      final pid = productoId(producto);
      if (pid == null) continue;

      final filasMenu = menuPorProducto[pid];
      if (filasMenu != null && filasMenu.isNotEmpty) {
        final tieneFilaActiva = filasMenu.any(
          (menuItem) => _estaActivo(menuItem),
        );
        if (tieneFilaActiva) {
          yaActivos++;
        } else {
          omitidos++;
        }
        continue;
      }

      try {
        if (_valorBooleano(_campoProducto(producto, 'disponibilidad')) !=
            true) {
          await ApiService.put(ApiRoutes.productoDisponibilidad(pid), {
            'disponibilidad': true,
          });
        }
        await ApiService.post(ApiRoutes.menu, {
          'producto_id': pid,
          'disponible': true,
        });
        agregados++;
      } catch (_) {
        errores++;
      }
    }

    return '$agregados agregados, $yaActivos ya en menú, '
        '$omitidos omitidos (quitados antes)'
        '${errores > 0 ? ', $errores con error' : ''}';
  }
}
