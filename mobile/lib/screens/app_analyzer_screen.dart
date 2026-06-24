import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// In MVP, on-device APK manifest parsing is stubbed with realistic sample apps.
/// Picking one sends its permission set to /analyze-app — the real engine does the rest.
const _sampleApps = [
  {
    'appName': 'FreeFlashlight Pro',
    'packageName': 'com.free.flashlight',
    'developer': 'Unknown',
    'isKnownDeveloper': false,
    'permissions': [
      'android.permission.READ_SMS',
      'android.permission.READ_CONTACTS',
      'android.permission.ACCESS_FINE_LOCATION',
      'android.permission.CAMERA',
      'android.permission.SYSTEM_ALERT_WINDOW',
      'android.permission.INTERNET',
    ],
  },
  {
    'appName': 'QuickNotes',
    'packageName': 'com.quicknotes.app',
    'developer': 'BrightApps Ltd',
    'isKnownDeveloper': true,
    'permissions': [
      'android.permission.INTERNET',
      'android.permission.ACCESS_NETWORK_STATE',
      'android.permission.VIBRATE',
    ],
  },
  {
    'appName': 'Photo Cleaner',
    'packageName': 'com.photo.cleaner',
    'developer': 'PixelWare',
    'isKnownDeveloper': true,
    'permissions': [
      'android.permission.READ_EXTERNAL_STORAGE',
      'android.permission.WRITE_EXTERNAL_STORAGE',
      'android.permission.ACCESS_COARSE_LOCATION',
      'android.permission.INTERNET',
    ],
  },
];

class AppAnalyzerScreen extends StatefulWidget {
  const AppAnalyzerScreen({super.key});

  @override
  State<AppAnalyzerScreen> createState() => _AppAnalyzerScreenState();
}

class _AppAnalyzerScreenState extends State<AppAnalyzerScreen> {
  AppAnalysis? _result;
  bool _loading = false;

  Future<void> _analyze(Map<String, dynamic> app) async {
    setState(() {
      _loading = true;
      _result = null;
    });
    try {
      final result = await context.read<AppState>().analyzeApp(app);
      setState(() => _result = result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App Risk Analyzer')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
              'Select an APK or installed app to analyze its permissions. '
              '(Sample apps shown for demo.)',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.7))),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _loading ? null : () {},
            icon: const Icon(Icons.upload_file),
            label: const Text('Pick APK file'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
          const SizedBox(height: 20),
          const SectionHeader('Installed apps'),
          const SizedBox(height: 8),
          ..._sampleApps.map((app) => Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.android)),
                  title: Text(app['appName'] as String),
                  subtitle: Text(
                      '${(app['permissions'] as List).length} permissions · ${app['developer']}'),
                  trailing: _loading
                      ? null
                      : const Icon(Icons.chevron_right),
                  onTap: _loading ? null : () => _analyze(app),
                ),
              )),
          if (_result != null) ...[
            const SizedBox(height: 24),
            _ReportCard(result: _result!),
          ],
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final AppAnalysis result;
  const _ReportCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forStatus(result.riskLevel);
    final label = '${result.riskLevel[0].toUpperCase()}${result.riskLevel.substring(1)} risk';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Text(result.appName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              VerdictBadge(status: result.riskLevel, text: label),
            ]),
            const SizedBox(height: 8),
            Text(result.summary),
            const SizedBox(height: 12),
            Row(children: [
              _Chip('${result.dangerousCount} dangerous', AppColors.danger),
              const SizedBox(width: 8),
              _Chip('${result.trackingCount} tracking', AppColors.warning),
              const SizedBox(width: 8),
              _Chip('Score ${result.score}', color),
            ]),
            const Divider(height: 28),
            const Text('Permission findings',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...result.findings.where((f) => f.weight > 0).map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.privacy_tip,
                        size: 18, color: AppColors.forStatus(_cat(f.category))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(f.reason,
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(f.permission,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha:0.5))),
                        ],
                      ),
                    ),
                  ]),
                )),
          ],
        ),
      ),
    );
  }

  String _cat(String c) {
    if (c == 'dangerous') return 'high';
    if (c == 'tracking' || c == 'meta') return 'medium';
    return 'low';
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;
  const _Chip(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: color.withValues(alpha:0.15), borderRadius: BorderRadius.circular(20)),
      child: Text(text,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
