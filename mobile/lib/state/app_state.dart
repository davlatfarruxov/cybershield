import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/api_service.dart';

/// Central app state. Screens listen to this; it talks to [ApiService].
/// Repository-style indirection so a real-time feed can replace polling later.
class AppState extends ChangeNotifier {
  final ApiService api;
  AppState(this.api);

  DashboardStats stats = DashboardStats.empty();
  List<Threat> threats = [];
  List<Article> articles = [];

  bool loadingDashboard = false;
  String? error;

  Future<void> refreshDashboard() async {
    loadingDashboard = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([api.securityScore(), api.threats()]);
      stats = results[0] as DashboardStats;
      threats = results[1] as List<Threat>;
    } catch (e) {
      error = e.toString();
    } finally {
      loadingDashboard = false;
      notifyListeners();
    }
  }

  Future<List<Article>> loadArticles() async {
    if (articles.isNotEmpty) return articles;
    articles = await api.articles();
    notifyListeners();
    return articles;
  }

  /// Scan a link, then refresh dashboard so stats stay accurate.
  Future<ScanResult> scan(String url, {String source = 'manual'}) async {
    final result = await api.scanLink(url, source: source);
    await refreshDashboard();
    return result;
  }

  Future<AppAnalysis> analyzeApp(Map<String, dynamic> payload) async {
    final result = await api.analyzeApp(payload);
    await refreshDashboard();
    return result;
  }

  Future<void> dismissThreat(String id) async {
    await api.dismissThreat(id);
    await refreshDashboard();
  }
}
