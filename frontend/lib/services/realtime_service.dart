import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import 'api_service.dart';

/// Cliente Socket.IO → actualizaciones en tiempo real.
class RealtimeService {
  RealtimeService._();
  static final RealtimeService instancia = RealtimeService._();

  io.Socket? _socket;
  final _pedidoCtrl = StreamController<Map<String, dynamic>>.broadcast();
  final _mesaCtrl = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get onPedido => _pedidoCtrl.stream;
  Stream<Map<String, dynamic>> get onMesa => _mesaCtrl.stream;

  bool get conectado => _socket?.connected == true;

  void conectar() {
    if (_socket != null) return;
    final base = ApiService.baseUrl;
    debugPrint('[realtime] conectando a $base');
    _socket = io.io(
      base,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(20)
          .setReconnectionDelay(2000)
          .build(),
    );
    _socket!
      ..onConnect((_) => debugPrint('[realtime] conectado'))
      ..onDisconnect((_) => debugPrint('[realtime] desconectado'))
      ..onConnectError((e) => debugPrint('[realtime] error: $e'))
      ..on('pedido:creado', (data) {
        if (data is Map) {
          _pedidoCtrl.add(Map<String, dynamic>.from(data));
        }
      })
      ..on('pedido:estado', (data) {
        if (data is Map) {
          _pedidoCtrl.add(Map<String, dynamic>.from(data));
        }
      })
      ..on('mesa:estado', (data) {
        if (data is Map) {
          _mesaCtrl.add(Map<String, dynamic>.from(data));
        }
      });
  }

  void desconectar() {
    _socket?.dispose();
    _socket = null;
  }
}
