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
  late final TextEditingController _stock;
  late final TextEditingController _stockMinimo;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _stock = TextEditingController(
      text: widget.producto['stock']?.toString() ?? '0',
    );
    _stockMinimo = TextEditingController(
      text: widget.producto['stock_minimo']?.toString() ?? '5',
    );
  }

  @override
  void dispose() {
    _stock.dispose();
    _stockMinimo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final id = widget.producto['id_producto'] ?? widget.producto['id'];
    if (id == null) {
      mostrarMensajeApp(context, 'No se encontró el ID del producto.');
      return;
    }
    final stock = int.tryParse(_stock.text.trim());
    final stockMinimo = int.tryParse(_stockMinimo.text.trim());
    if (stock == null || stock < 0) {
      mostrarMensajeApp(context, 'Ingresa un stock válido (0 o mayor).');
      return;
    }
    if (stockMinimo == null || stockMinimo < 0) {
      mostrarMensajeApp(context, 'Ingresa un mínimo válido (0 o mayor).');
      return;
    }
    setState(() => _guardando = true);
    try {
      await ProductoAdminService.actualizarStock(
        id,
        stock,
        stockMinimo: stockMinimo,
      );
      if (!mounted) return;
      mostrarMensajeApp(context, 'Stock actualizado.');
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
                widget.producto['nombre']?.toString() ?? 'Producto',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _stock,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white, fontSize: 20),
                textAlign: TextAlign.center,
                decoration: AppTheme.redInput(hint: 'Cantidad'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _stockMinimo,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white, fontSize: 20),
                textAlign: TextAlign.center,
                decoration: AppTheme.redInput(hint: 'Mínimo para alerta'),
              ),
              const SizedBox(height: 20),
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
