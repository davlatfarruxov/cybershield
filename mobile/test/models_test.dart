import 'package:flutter_test/flutter_test.dart';
import 'package:cybershield/models/models.dart';

void main() {
  test('ScanResult parses a dangerous verdict', () {
    final r = ScanResult.fromJson({
      'id': '1',
      'url': 'http://evil.tk',
      'domain': 'evil.tk',
      'verdict': 'dangerous',
      'score': 80,
      'title': 'Dangerous link',
      'explanation': 'bad',
      'reasons': ['Suspicious TLD'],
    });
    expect(r.isDangerous, isTrue);
    expect(r.reasons, contains('Suspicious TLD'));
  });

  test('DashboardStats.empty is a perfect score', () {
    expect(DashboardStats.empty().securityScore, 100);
  });

  test('AppAnalysis parses findings', () {
    final a = AppAnalysis.fromJson({
      'id': '2',
      'appName': 'X',
      'riskLevel': 'high',
      'score': 90,
      'summary': 's',
      'dangerousCount': 2,
      'trackingCount': 1,
      'findings': [
        {'permission': 'p', 'category': 'dangerous', 'weight': 25, 'reason': 'r'}
      ],
    });
    expect(a.riskLevel, 'high');
    expect(a.findings.first.weight, 25);
  });
}
