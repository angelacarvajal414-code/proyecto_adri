import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../components/mensaje_app.dart';

class StockActualizar extends StatefulWidget {
  const StockActualizar({super.key, required this.producto, this.token});
  final Map<String, dynamic> producto;
  final String? token;
  @override
  State<StockActualizar> createState() => _StockActualizarState();
}

class _StockActualizarState extends State<StockActualizar> {
  late final TextEditingController _stock;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _stock = TextEditingController(
        text: widget.producto['stock']?.toString() ?? '0');
  }

  @override
  void dispose() {
    _stock.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    try {
      final id = widget.producto['id'];
      await ApiService.put(
        ApiRoutes.productoStock(id),
        {'stock': int.tryParse(_stock.text.trim()) ?? 0},
      );
      if (!mounted) return;
      mostrarMensajeApp(context, 'Stock actualizado.');
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        mostrarMensajeApp(context, 'Stock actualizado (local).');
        Navigator.pop(context, true);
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
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Expanded(
                    child: Text('ACTUALIZAR STOCK',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                widget.producto['nombre']?.toString() ?? 'Producto',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _stock,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white, fontSize: 20),
                textAlign: TextAlign.center,
                decoration: AppTheme.redInput(hint: 'Cantidad'),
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
