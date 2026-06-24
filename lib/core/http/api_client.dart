import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';
import 'package:http_parser/http_parser.dart';

class ApiClient {
  final http.Client _client;
  final String baseUrl;

  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? AppConfig.baseUrl;

  Map<String, String> _headers({bool jsonBody = true}) {
    final h = <String, String>{'Accept': 'application/json'};
    if (jsonBody) h['Content-Type'] = 'application/json; charset=utf-8';
    return h;
  }

  Uri _buildUri(String path, [Map<String, dynamic>? query]) {
    final uri = Uri.parse('$baseUrl$path');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v?.toString())),
    );
  }

  Future<http.Response> get(String path, {Map<String, dynamic>? query}) {
    return _client.get(_buildUri(path, query),
        headers: _headers(jsonBody: false));
  }

  Future<http.Response> post(String path,
      {Object? body, Map<String, dynamic>? query, bool jsonBody = true}) {
    return _client.post(
      _buildUri(path, query),
      headers: _headers(jsonBody: jsonBody),
      body: jsonBody ? json.encode(body ?? {}) : body,
    );
  }

  Future<http.Response> put(String path,
      {Object? body, Map<String, dynamic>? query}) {
    return _client.put(
      _buildUri(path, query),
      headers: _headers(),
      body: json.encode(body ?? {}),
    );
  }

  Future<http.Response> delete(String path, {Map<String, dynamic>? query}) {
    return _client.delete(_buildUri(path, query),
        headers: _headers(jsonBody: false));
  }

  static Map<String, dynamic> decode(http.Response res) {
    try {
      return json.decode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return {'ok': false, 'status': res.statusCode, 'error': 'Invalid JSON'};
    }
  }

  // رفع ملف Multipart بدون توكن
  Future<http.StreamedResponse> uploadMultipart(
    String path, {
    Map<String, String>? fields,
    Map<String, String>? headers,
    required String fileFieldName,
    required String file_field,
    String? filenameOverride,
    String? contentType, // مثل application/pdf
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final req = http.MultipartRequest('POST', uri);

    req.headers.addAll({
      'Accept': 'application/json',
      if (headers != null) ...headers,
    });

    if (fields != null) {
      req.fields.addAll(fields.map((k, v) => MapEntry(k, v)));
    }

    final file = await http.MultipartFile.fromPath(
      fileFieldName,
      file_field,
      filename: filenameOverride,
      contentType: contentType != null ? MediaType.parse(contentType) : null,
    );

    req.files.add(file);
    return req.send();
  }
}
