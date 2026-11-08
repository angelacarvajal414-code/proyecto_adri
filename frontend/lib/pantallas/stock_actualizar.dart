import 'package:flutter/material.dart';

import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/producto_admin_service.dart';
import '../theme/app_theme.dart';

class StockActualizar extends StatefulWidget {
  const StockActualizar({super.key, required this.producto, this.token});
  final Map<String, dynamic> producto;
  final String? token;
  @override
  State<StockActualizar> createState() => _StockActualizarState();
}

class _StockActualizarState extends State<StockActualizar> {
  late final int _stockActual;
  late final TextEditingController _nuevoStock;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _stockActual =
        num.tryParse(widget.producto['stock']?.toString() ?? '')?.toInt() ?? 0;
    _nuevoStock = TextEditingController(text: '$_stockActual');
  }

  @override
  void dispose() {
    _nuevoStock.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final id = widget.producto['id_producto'] ?? widget.producto['id'];
    if (id == null) {
      mostrarMensajeApp(context, 'No se encontró el ID del producto.');
      return;
    }
    final nuevo = int.tryParse(_nuevoStock.text.trim());
    if (nuevo == null || nuevo < 0) {
      mostrarMensajeApp(context, 'Ingresa un stock válido (0 o mayor).');
      return;
    }
    setState(() => _guardando = true);
    try {
      await ProductoAdminService.actualizarStock(id, nuevo);
      if (!mounted) return;
      mostrarMensajeApp(context, 'Stock actualizado a $nuevo.');
      // true → inventario y otras pantallas recargan al volver
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) {
        mostrarMensajeApp(context, 'No se pudo conectar con el servidor.');
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nombre = widget.producto['nombre']?.toString() ?? 'Producto';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'ACTUALIZAR STOCK', showBack: true),
              const SizedBox(height: 24),
              Text(
                nombre,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Stock actual',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  border: Border.all(color: const Color(0xFF2A2A2A)),
                ),
                child: Text(
                  '$_stockActual',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 20),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Nuevo stock',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nuevoStock,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white, fontSize: 20),
                textAlign: TextAlign.center,
                decoration: AppTheme.redInput(hint: 'Nuevo stock'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _guardando ? null : _guardar,
                style: AppTheme.primaryButtonStyle(height: 54),
                child: Text(_guardando ? 'GUARDANDO...' : 'GUARDAR STOCK'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
