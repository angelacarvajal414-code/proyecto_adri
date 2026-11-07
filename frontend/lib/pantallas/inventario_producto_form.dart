import 'package:flutter/material.dart';

import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/producto_admin_service.dart';
import '../theme/app_theme.dart';

class InventarioProductoForm extends StatefulWidget {
  const InventarioProductoForm({super.key});

  @override
  State<InventarioProductoForm> createState() => _InventarioProductoFormState();
}

class _InventarioProductoFormState extends State<InventarioProductoForm> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _descripcion = TextEditingController();
  final _stock = TextEditingController(text: '0');
  final _stockMinimo = TextEditingController(text: '5');
  bool _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _stock.dispose();
    _stockMinimo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);
    try {
      await ProductoAdminService.crearInventario(
        nombre: _nombre.text.trim(),
        descripcion: _descripcion.text.trim(),
        stock: int.parse(_stock.text.trim()),
        stockMinimo: int.parse(_stockMinimo.text.trim()),
      );
      if (!mounted) return;
      mostrarMensajeApp(context, 'Artículo agregado al inventario.');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (e) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo guardar: $e');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  String? _validarCantidad(String? value) {
    final cantidad = int.tryParse(value?.trim() ?? '');
    if (cantidad == null || cantidad < 0) {
      return 'Ingresa un número entero igual o mayor que cero.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const ScreenHeader(
                title: 'NUEVO ARTÍCULO DE INVENTARIO',
                showBack: true,
              ),
              const SizedBox(height: 16),
              _campo(
                label: 'Nombre',
                controller: _nombre,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'El nombre es obligatorio.'
                    : null,
              ),
              _campo(
                label: 'Descripción (opcional)',
                controller: _descripcion,
                maxLines: 3,
              ),
              _campo(
                label: 'Cantidad actual',
                controller: _stock,
                keyboardType: TextInputType.number,
                validator: _validarCantidad,
              ),
              _campo(
                label: 'Avisar cuando queden',
                controller: _stockMinimo,
                keyboardType: TextInputType.number,
                validator: _validarCantidad,
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(
                  'Este artículo se guardará en inventario y no se agregará al menú.',
                  style: TextStyle(color: Colors.white60),
                ),
              ),
              ElevatedButton(
                onPressed: _guardando ? null : _guardar,
                style: AppTheme.primaryButtonStyle(height: 54),
                child: Text(
                  _guardando ? 'GUARDANDO...' : 'AGREGAR AL INVENTARIO',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campo({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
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
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            validator: validator,
            style: const TextStyle(color: Colors.white),
            decoration: AppTheme.redInput(),
          ),
        ],
      ),
    );
  }
}
