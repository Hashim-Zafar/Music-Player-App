import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/search_type.dart';

class SpotifyApiService {
  static const _tokenUrl = 'https://accounts.spotify.com/api/token';
  static const _baseUrl = 'api.spotify.com';

  String? _accessToken;

  Future<void> _fetchToken() async {
    final credentials = base64Encode(
      utf8.encode(
        '${ApiConfig.spotifyClientId}:${ApiConfig.spotifyClientSecret}',
      ),
    );

    final response = await http.post(
      Uri.parse(_tokenUrl),
      headers: {
        'Authorization': 'Basic $credentials',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {'grant_type': 'client_credentials'},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      _accessToken = json['access_token'];
    } else {
      throw Exception('Failed to get token: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? query,
  ]) async {
    if (_accessToken == null) await _fetchToken();

    final uri = Uri.https(_baseUrl, path, query);

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $_accessToken'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      // Token might be expired → retry once
      if (response.statusCode == 401) {
        _accessToken = null;
        return _get(path, query); // retry
      }
      throw Exception('API Error ${response.statusCode}: ${response.body}');
    }
  }

  Future<List<dynamic>> search(String query, SearchType type) async {
    final data = await _get('/v1/search', {
      'q': query,
      'type': type.name,
      'limit': '20',
    });
    return data['${type.name}s']['items'] as List<dynamic>;
  }

  // ✅ This works perfectly with client credentials
  Future<List<dynamic>> getAlbumTracks(String albumId) async {
    final data = await _get('/v1/albums/$albumId/tracks', {'limit': '50'});
    return data['items'] as List<dynamic>;
  }

  // ✅ This works reliably
  Future<List<dynamic>> getArtistAlbums(String artistId) async {
    final data = await _get('/v1/artists/$artistId/albums', {
      'limit': '20',
      'include_groups': 'album,single', // optional: include singles
    });
    return data['items'] as List<dynamic>;
  }

  // ⚠️ This may return empty or error with client credentials
  // Only include if you want to try (some artists work in US market)
  Future<List<dynamic>> getArtistTopTracks(String artistId) async {
    final data = await _get('/v1/artists/$artistId/top-tracks', {
      'market': 'US', // required
    });
    return data['tracks'] as List<dynamic>;
  }
}
