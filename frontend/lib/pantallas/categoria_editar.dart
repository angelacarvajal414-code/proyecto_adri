import 'package:flutter/material.dart';

import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/categoria_service.dart';
import '../theme/app_theme.dart';

class CategoriaEditar extends StatefulWidget {
  const CategoriaEditar({super.key, this.categoria, this.token});
  final Map<String, dynamic>? categoria;
  final String? token;
  @override
  State<CategoriaEditar> createState() => _CategoriaEditarState();
}

class _CategoriaEditarState extends State<CategoriaEditar> {
  late final TextEditingController _nombre;
  late String _tipo;
  bool _guardando = false;
  bool get _esNuevo => widget.categoria == null;

  @override
  void initState() {
    super.initState();
    final c = widget.categoria ?? {};
    _nombre = TextEditingController(text: c['nombre']?.toString() ?? '');
    _tipo = CategoriaService.tipoDe(c);
  }

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      mostrarMensajeApp(context, 'El nombre es obligatorio.');
      return;
    }
    setState(() => _guardando = true);
    try {
      if (_esNuevo) {
        await CategoriaService.crear(nombre: nombre, tipo: _tipo);
      } else {
        final id = CategoriaService.idDe(widget.categoria!);
        if (id == null) throw const FormatException('ID inválido');
        await CategoriaService.actualizar(
          id: id,
          nombre: nombre,
          tipo: _tipo,
        );
      }
      if (!mounted) return;
      mostrarMensajeApp(
        context,
        _esNuevo ? 'Categoría creada.' : 'Categoría actualizada.',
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

  String get _ayudaTipo {
    switch (_tipo) {
      case CategoriaService.tipoAdicionales:
        return 'Extras disponibles al pedir un producto (queso, salsa…).';
      case CategoriaService.tipoInsumos:
        return 'Solo inventario de insumos (carnes, aseo…). No van al menú.';
      default:
        return 'Platos y bebidas visibles en el menú y en gestión de productos.';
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
                title: _esNuevo ? 'NUEVA CATEGORÍA' : 'EDITAR CATEGORÍA',
                showBack: true,
              ),
              const SizedBox(height: 16),
              const Text(
                'Nombre',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nombre,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.redInput(hint: 'Ej. Platos fuertes'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tipo',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _tipo,
                    isExpanded: true,
                    dropdownColor: AppColors.primaryDark,
                    style: const TextStyle(color: Colors.white),
                    items: CategoriaService.tipos
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(CategoriaService.etiquetaTipo(t)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _tipo = v);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _ayudaTipo,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 24),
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
}
