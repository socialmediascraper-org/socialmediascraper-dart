/// Official zero-dependency Dart SDK for Social Media Scraper (https://socialmediascraper.org/).
library socialmediascraper;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

const String defaultBaseUrl = 'https://socialmediascraper.org';

class SocialMediaScraperException implements Exception {
  final int statusCode;
  final String message;
  final Object? body;
  SocialMediaScraperException(this.message, {this.statusCode = 0, this.body});
  @override
  String toString() => 'SocialMediaScraperException($statusCode): $message';
}

class SocialMediaScraperClient {
  final String apiKey;
  final String baseUrl;
  final HttpClient _http;

  SocialMediaScraperClient({
    String? apiKey,
    this.baseUrl = defaultBaseUrl,
    HttpClient? httpClient,
  })  : apiKey = apiKey ?? Platform.environment['SOCIALMEDIASCRAPER_API_KEY'] ?? '',
        _http = httpClient ?? HttpClient();

  String _randomKey() {
    final rng = Random.secure();
    return List<int>.generate(16, (_) => rng.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String> params = const {},
    String? idempotencyKey,
  }) async {
    if (apiKey.isEmpty) {
      throw SocialMediaScraperException('Missing SOCIALMEDIASCRAPER_API_KEY', statusCode: 401);
    }
    final clean = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('${baseUrl.replaceAll(RegExp(r'/+$'), '')}$clean')
        .replace(queryParameters: params.isEmpty ? null : params);
    final req = await _http.getUrl(uri);
    req.headers.set('Accept', 'application/json');
    req.headers.set('User-Agent', 'socialmediascraper-dart/1.0.0');
    req.headers.set('x-api-key', apiKey);
    req.headers.set('Idempotency-Key', idempotencyKey ?? _randomKey());
    final res = await req.close();
    final raw = await utf8.decodeStream(res);
    final decoded = raw.isEmpty ? <String, dynamic>{} : jsonDecode(raw);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SocialMediaScraperException('HTTP ${res.statusCode}', statusCode: res.statusCode, body: decoded);
    }
    return decoded is Map<String, dynamic> ? decoded : {'data': decoded};
  }

  Future<Map<String, dynamic>> tiktokProfile(String handle) =>
      get('/v1/tiktok/profile', params: {'handle': handle});

  Future<Map<String, dynamic>> instagramProfile(String handle) =>
      get('/v1/instagram/profile', params: {'handle': handle});

  void close() => _http.close();
}
