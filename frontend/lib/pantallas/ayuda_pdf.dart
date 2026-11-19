import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';

class AyudaPdf extends StatefulWidget {
  const AyudaPdf({super.key});

  @override
  State<AyudaPdf> createState() => _AyudaPdfState();
}

class _AyudaPdfState extends State<AyudaPdf> {
  PdfControllerPinch? _controller;
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_cargarPdf());
  }

  Future<void> _cargarPdf() async {
    try {
      final datos = await rootBundle.load('assets/pdf/manual_usuario.pdf');
      final directorio = await getTemporaryDirectory();
      final archivo = File(
        '${directorio.path}${Platform.pathSeparator}manual_usuario.pdf',
      );
      await archivo.writeAsBytes(
        datos.buffer.asUint8List(datos.offsetInBytes, datos.lengthInBytes),
        flush: true,
      );
      final documento = await PdfDocument.openFile(archivo.path);
      final controlador = PdfControllerPinch(
        document: Future<PdfDocument>.value(documento),
      );
      if (!mounted) {
        controlador.dispose();
        return;
      }
      setState(() {
        _controller = controlador;
        _cargando = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo cargar el manual PDF: $error';
        _cargando = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        title: const Text('Manual de usuario (PDF)'),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC41E1E)),
            )
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            )
          : controller == null
          ? const Center(
              child: Text(
                'El visor PDF no está disponible.',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : PdfViewPinch(
              controller: controller,
              builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
                options: const DefaultBuilderOptions(),
                documentLoaderBuilder: (_) => const Center(
                  child: CircularProgressIndicator(color: Color(0xFFC41E1E)),
                ),
                errorBuilder: (_, error) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No se pudo mostrar el manual PDF: $error',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
