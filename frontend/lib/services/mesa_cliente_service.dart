import 'api_service.dart';

class MesaClienteService {
  /// Mesas libres/disponibles para el cliente al confirmar pedido.
  static Future<List<Map<String, dynamic>>> disponibles() async {
    final respuesta = await ApiService.get(ApiRoutes.mesas);
    final datos = respuesta['mesas'] ?? respuesta['data'];
    
    if (datos is! List) {
      throw const FormatException('Lista de mesas inválida.');
    }

    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where((mesa) {
          final estado = mesa['estado']?.toString().toLowerCase() ?? '';
          return estado.contains('libre') || estado.contains('disponible');
        })
        .where((mesa) {
          // Validamos que el ID exista (compatible con UUID de Supabase)
          final id = mesa['id']?.toString();
          return id != null && id.isNotEmpty;
        })
        .toList();
  }

  static int? numeroDe(List<Map<String, dynamic>> mesas, String? mesaId) {
    if (mesaId == null) return null;
    for (final m in mesas) {
      // Comparamos el ID como String en lugar de int.tryParse
      if (m['id']?.toString() == mesaId) {
        return int.tryParse(m['numero']?.toString() ?? '');
      }
    }
    return null;
  }
}
