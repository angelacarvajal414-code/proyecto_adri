import 'api_service.dart';
import 'pedido_cliente_service.dart';
import 'session_service.dart';

class ChatRetrasoService {
  static Future<String> reportar(String? idPedido) async {
    final orderId = idPedido?.trim();
    final userId = SessionService.instancia.userId;
    if (orderId == null || orderId.isEmpty || userId == null) {
      return 'Inicia sesión y elige un pedido para reportar retraso.';
    }
    try {
      await PedidoClienteService.reportarRetraso(
        orderId: orderId,
        userId: userId,
        message: 'Mi pedido está tardando más de lo esperado.',
      );
      return 'Retraso notificado al administrador. Te contactarán pronto.';
    } on ApiException catch (e) {
      return 'No se pudo enviar el reporte: ${e.message}';
    } catch (_) {
      return 'No se pudo enviar el reporte. Revisa tu conexión.';
    }
  }
}
