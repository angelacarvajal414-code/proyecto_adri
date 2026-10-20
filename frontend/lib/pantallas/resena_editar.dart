import 'package:flutter/material.dart';

import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class ResenaEditar extends StatefulWidget {
  const ResenaEditar({
    super.key,
    required this.item,
    this.resena,
    this.token,
    this.usuario,
    this.pedidoId,
  });

  final Map<String, dynamic> item;
  final Map<String, dynamic>? resena;
  final String? token;
  final Map<String, dynamic>? usuario;
  final String? pedidoId;

  @override
  State<ResenaEditar> createState() => _ResenaEditarState();
}

class _ResenaEditarState extends State<ResenaEditar> {
  late int _calificacion;
  late final TextEditingController _comentario;
  bool _guardando = false;

  bool get _esNueva => widget.resena == null;

  @override
  void initState() {
    super.initState();
    _calificacion =
        int.tryParse(widget.resena?['calificacion']?.toString() ?? '') ?? 5;
    _comentario = TextEditingController(
      text: widget.resena?['comentario']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _comentario.dispose();
    super.dispose();
  }

  dynamic get _productoId {
    final p = widget.item['productos'];
    if (p is Map) return p['id'];
    return widget.item['id'];
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    try {
      final body = {
        'id_producto': _productoId,
        'calificacion': _calificacion,
        'comentario': _comentario.text.trim(),
        if (widget.pedidoId != null) 'id_pedido': widget.pedidoId,
      };
      if (_esNueva) {
        await ApiService.post('/api/resenas/', body, token: widget.token);
      } else {
        await ApiService.put(
          '/api/resenas/${widget.resena!['id']}',
          body,
          token: widget.token,
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar la reseña.')),
      );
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
                title: _esNueva ? 'NUEVA RESEÑA' : 'EDITAR RESEÑA',
                showBack: true,
              ),
              const SizedBox(height: 16),
              const Text(
                'Calificación',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(
                  5,
                  (i) => IconButton(
                    onPressed: () => setState(() => _calificacion = i + 1),
                    icon: Icon(
                      i < _calificacion ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _comentario,
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.redInput(hint: 'Tu comentario...'),
              ),
              const Spacer(),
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
