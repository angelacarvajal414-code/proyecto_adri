import 'api_service.dart';

class AdicionalService {
  static Future<List<Map<String, dynamic>>> listar() async {
    final r = await ApiService.get(ApiRoutes.adicionales);
    final datos = r['adicionales'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Lista de adicionales inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
