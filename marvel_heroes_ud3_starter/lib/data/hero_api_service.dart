import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../model/hero_item.dart';

class HeroApiService {
  HeroApiService({http.Client? client, String? projectUrl, String? publishableKey})
      : _client = client ?? http.Client(),
        projectUrl = projectUrl ?? const String.fromEnvironment('SUPABASE_URL'),
        publishableKey = publishableKey ??
            const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  final http.Client _client;
  final String projectUrl;
  final String publishableKey;

  // RETO UD3 A1: GET HTTPS, cabeceras, estado, lista JSON y HeroItem.fromJson.
  Future<List<HeroItem>> fetchCatalog() async {
    if (projectUrl.isEmpty || publishableKey.isEmpty) {
      throw StateError('Falta configurar SUPABASE_URL o SUPABASE_PUBLISHABLE_KEY');
    }

    final uri = Uri.parse(projectUrl).replace(
      path: '/rest/v1/hero_extras',
      queryParameters: const {
        'select': 'hero_id,nombre,imagen_url,estadisticas,team,extra_info',
        'order': 'nombre.asc,hero_id.asc',
      },
    );

    final response = await _client.get(
      uri,
      headers: {
        'apikey': publishableKey,
        'Accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw HttpException('Error HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const FormatException('La respuesta JSON no es una lista');
    }

    return decoded.map((item) {
      if (item is! Map) {
        throw const FormatException('Elemento de catálogo inválido');
      }
      return HeroItem.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  void close() => _client.close();
}

