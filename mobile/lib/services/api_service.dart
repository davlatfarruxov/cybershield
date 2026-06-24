import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/models.dart';

/// Thin HTTP client for the CyberShield API.
/// Base URL is injected at build time:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api
class ApiService {
  static const _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000/api',
  );

  String? _deviceId;

  /// Anonymous, persisted device id (no PII) used to scope data.
  Future<String> _device() async {
    if (_deviceId != null) return _deviceId!;
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString('deviceId');
    if (id == null) {
      id = const Uuid().v4();
      await prefs.setString('deviceId', id);
    }
    _deviceId = id;
    return id;
  }

  Future<Map<String, String>> _headers() async => {
        'Content-Type': 'application/json',
        'X-Device-Id': await _device(),
      };

  Uri _u(String path) => Uri.parse('$_baseUrl$path');

  dynamic _unwrap(http.Response res) {
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (body['ok'] == true) return body['data'];
    final err = body['error'] ?? {};
    throw ApiException(err['message']?.toString() ?? 'Request failed');
  }

  Future<ScanResult> scanLink(String url, {String source = 'manual'}) async {
    final res = await http.post(_u('/scan-link'),
        headers: await _headers(), body: jsonEncode({'url': url, 'source': source}));
    return ScanResult.fromJson(_unwrap(res) as Map<String, dynamic>);
  }

  Future<AppAnalysis> analyzeApp(Map<String, dynamic> payload) async {
    final res = await http.post(_u('/analyze-app'),
        headers: await _headers(), body: jsonEncode(payload));
    return AppAnalysis.fromJson(_unwrap(res) as Map<String, dynamic>);
  }

  Future<DashboardStats> securityScore() async {
    final res = await http.get(_u('/security-score'), headers: await _headers());
    return DashboardStats.fromJson(_unwrap(res) as Map<String, dynamic>);
  }

  Future<List<Threat>> threats() async {
    final res = await http.get(_u('/threats'), headers: await _headers());
    return (_unwrap(res) as List)
        .map((e) => Threat.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> dismissThreat(String id) async {
    await http.patch(_u('/threats/$id'),
        headers: await _headers(), body: jsonEncode({'acknowledged': true}));
  }

  Future<List<Article>> articles() async {
    final res = await http.get(_u('/articles'), headers: await _headers());
    return (_unwrap(res) as List)
        .map((e) => Article.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}
