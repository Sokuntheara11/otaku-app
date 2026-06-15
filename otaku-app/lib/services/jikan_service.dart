import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/anime.dart';

/// Thin wrapper around the Jikan v4 REST API (https://docs.api.jikan.moe).
/// No API key required. Be polite with rate limits: 3 req/s, 60 req/min.
class JikanService {
  static const String _base = 'https://api.jikan.moe/v4';

  /// GET helper — throws on non-2xx and returns `data` array/object.
  Future<dynamic> _get(String path) async {
    final res = await http.get(Uri.parse('$_base$path'));
    if (res.statusCode != 200) {
      throw Exception('Jikan ${res.statusCode}: ${res.reasonPhrase}');
    }
    return (jsonDecode(res.body) as Map<String, dynamic>)['data'];
  }

  /// All-time top anime.
  Future<List<Anime>> topAnime() async {
    final data = await _get('/top/anime?limit=24') as List;
    return data.map((e) => Anime.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Current season's airing anime.
  Future<List<Anime>> seasonNow() async {
    final data = await _get('/seasons/now?limit=24') as List;
    return data.map((e) => Anime.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Search by title (SFW filter on).
  Future<List<Anime>> search(String query) async {
    if (query.trim().isEmpty) return [];
    final q = Uri.encodeQueryComponent(query.trim());
    final data = await _get('/anime?q=$q&limit=24&sfw=true') as List;
    return data.map((e) => Anime.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Full details for a single anime by MAL id.
  Future<Anime> details(int id) async {
    final data = await _get('/anime/$id/full') as Map<String, dynamic>;
    return Anime.fromJson(data);
  }
}
