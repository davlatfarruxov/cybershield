// Data models mirroring the CyberShield API contracts.

class ScanResult {
  final String id;
  final String url;
  final String domain;
  final String verdict; // safe | warning | dangerous
  final int score;
  final String title;
  final String explanation;
  final List<String> reasons;

  ScanResult({
    required this.id,
    required this.url,
    required this.domain,
    required this.verdict,
    required this.score,
    required this.title,
    required this.explanation,
    required this.reasons,
  });

  bool get isDangerous => verdict == 'dangerous';

  factory ScanResult.fromJson(Map<String, dynamic> j) => ScanResult(
        id: (j['id'] ?? '').toString(),
        url: j['url'] ?? '',
        domain: j['domain'] ?? '',
        verdict: j['verdict'] ?? 'safe',
        score: (j['score'] ?? 0) as int,
        title: j['title'] ?? '',
        explanation: j['explanation'] ?? '',
        reasons: List<String>.from(j['reasons'] ?? const []),
      );
}

class AppFinding {
  final String permission;
  final String category;
  final int weight;
  final String reason;

  AppFinding(this.permission, this.category, this.weight, this.reason);

  factory AppFinding.fromJson(Map<String, dynamic> j) => AppFinding(
        j['permission'] ?? '',
        j['category'] ?? '',
        (j['weight'] ?? 0) as int,
        j['reason'] ?? '',
      );
}

class AppAnalysis {
  final String id;
  final String appName;
  final String riskLevel; // low | medium | high
  final int score;
  final String summary;
  final int dangerousCount;
  final int trackingCount;
  final List<AppFinding> findings;

  AppAnalysis({
    required this.id,
    required this.appName,
    required this.riskLevel,
    required this.score,
    required this.summary,
    required this.dangerousCount,
    required this.trackingCount,
    required this.findings,
  });

  factory AppAnalysis.fromJson(Map<String, dynamic> j) => AppAnalysis(
        id: (j['id'] ?? '').toString(),
        appName: j['appName'] ?? '',
        riskLevel: j['riskLevel'] ?? 'low',
        score: (j['score'] ?? 0) as int,
        summary: j['summary'] ?? '',
        dangerousCount: (j['dangerousCount'] ?? 0) as int,
        trackingCount: (j['trackingCount'] ?? 0) as int,
        findings: (j['findings'] as List? ?? [])
            .map((e) => AppFinding.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class DashboardStats {
  final int securityScore;
  final String rating;
  final int linksScanned;
  final int dangerousLinks;
  final int appsAnalyzed;
  final int activeThreats;

  DashboardStats({
    required this.securityScore,
    required this.rating,
    required this.linksScanned,
    required this.dangerousLinks,
    required this.appsAnalyzed,
    required this.activeThreats,
  });

  factory DashboardStats.empty() => DashboardStats(
        securityScore: 100,
        rating: 'Excellent',
        linksScanned: 0,
        dangerousLinks: 0,
        appsAnalyzed: 0,
        activeThreats: 0,
      );

  factory DashboardStats.fromJson(Map<String, dynamic> j) => DashboardStats(
        securityScore: (j['securityScore'] ?? 100) as int,
        rating: j['rating'] ?? 'Excellent',
        linksScanned: (j['linksScanned'] ?? 0) as int,
        dangerousLinks: (j['dangerousLinks'] ?? 0) as int,
        appsAnalyzed: (j['appsAnalyzed'] ?? 0) as int,
        activeThreats: (j['activeThreats'] ?? 0) as int,
      );
}

class Threat {
  final String id;
  final String channel;
  final String title;
  final String description;
  final String severity;
  final bool acknowledged;
  final DateTime createdAt;

  Threat({
    required this.id,
    required this.channel,
    required this.title,
    required this.description,
    required this.severity,
    required this.acknowledged,
    required this.createdAt,
  });

  factory Threat.fromJson(Map<String, dynamic> j) => Threat(
        id: (j['id'] ?? '').toString(),
        channel: j['channel'] ?? 'link',
        title: j['title'] ?? '',
        description: j['description'] ?? '',
        severity: j['severity'] ?? 'high',
        acknowledged: j['acknowledged'] == true,
        createdAt: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
      );
}

class Article {
  final String slug;
  final String title;
  final String category;
  final String icon;
  final String summary;
  final String body;
  final int readMinutes;

  Article({
    required this.slug,
    required this.title,
    required this.category,
    required this.icon,
    required this.summary,
    required this.body,
    required this.readMinutes,
  });

  factory Article.fromJson(Map<String, dynamic> j) => Article(
        slug: j['slug'] ?? '',
        title: j['title'] ?? '',
        category: j['category'] ?? '',
        icon: j['icon'] ?? '',
        summary: j['summary'] ?? '',
        body: j['body'] ?? '',
        readMinutes: (j['readMinutes'] ?? 1) as int,
      );
}
