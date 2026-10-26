import 'package:flutter/material.dart';

import '../components/mensaje_app.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/menu_cliente_service.dart';
import '../services/resena_cliente_service.dart';
import '../theme/app_theme.dart';

class ResenaEditar extends StatefulWidget {
  const ResenaEditar({
    super.key,
    required this.item,
    this.resena,
    this.token,
    this.usuario,
  });
  final Map<String, dynamic> item;
  final Map<String, dynamic>? resena;
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<ResenaEditar> createState() => _ResenaEditarState();
}

class _ResenaEditarState extends State<ResenaEditar> {
  late final TextEditingController _comentario;
  int _calificacion = 5;
  bool _guardando = false;
  bool get _esNuevo => widget.resena == null;

  @override
  void initState() {
    super.initState();
    _comentario = TextEditingController(
      text: widget.resena?['comentario']?.toString() ?? '',
    );
    _calificacion =
        int.tryParse(widget.resena?['calificacion']?.toString() ?? '') ?? 5;
  }

  @override
  void dispose() {
    _comentario.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    try {
      if (_esNuevo) {
        final pid = MenuClienteService.productoId(widget.item);
        if (pid == null) throw const FormatException('ID de producto inválido.');
        await ResenaClienteService.crear(
          productoId: pid,
          calificacion: _calificacion,
          comentario: _comentario.text.trim(),
        );
      } else {
        await ResenaClienteService.actualizar(
          id: widget.resena!['id'],
          calificacion: _calificacion,
          comentario: _comentario.text.trim(),
        );
      }
      if (!mounted) return;
      mostrarMensajeApp(context, 'Reseña guardada.');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (e) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo guardar: $e');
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
              ScreenHeader(
                title: _esNuevo ? 'NUEVA RESEÑA' : 'EDITAR RESEÑA',
                showBack: true,
              ),
              const SizedBox(height: 16),
              const Text('Calificación', style: TextStyle(color: Colors.white)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final n = i + 1;
                  return IconButton(
                    onPressed: () => setState(() => _calificacion = n),
                    icon: Icon(
                      n <= _calificacion ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                  );
                }),
              ),
              TextField(
                controller: _comentario,
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.redInput(hint: 'Tu comentario...'),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'GUARDAR',
                loading: _guardando,
                onPressed: _guardar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
