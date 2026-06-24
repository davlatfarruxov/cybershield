import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'threats_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final stats = state.stats;

    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          Icon(Icons.shield, color: AppColors.primary),
          SizedBox(width: 8),
          Text('CyberShield'),
        ]),
      ),
      body: RefreshIndicator(
        onRefresh: state.refreshDashboard,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            // Security score hero
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Column(
                  children: [
                    ScoreRing(score: stats.securityScore, label: stats.rating),
                    const SizedBox(height: 12),
                    Text('Your Security Score',
                        style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha:0.7))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                StatCard(
                    icon: Icons.travel_explore,
                    value: '${stats.linksScanned}',
                    label: 'Links scanned',
                    color: AppColors.primary),
                StatCard(
                    icon: Icons.dangerous,
                    value: '${stats.dangerousLinks}',
                    label: 'Dangerous links',
                    color: AppColors.danger),
                StatCard(
                    icon: Icons.apps,
                    value: '${stats.appsAnalyzed}',
                    label: 'Apps analyzed',
                    color: AppColors.warning),
                StatCard(
                    icon: Icons.notifications_active,
                    value: '${stats.activeThreats}',
                    label: 'Threat alerts',
                    color: AppColors.danger),
              ],
            ),
            const SizedBox(height: 24),
            SectionHeader(
              'Recent threats',
              trailing: TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ThreatsScreen())),
                child: const Text('See all'),
              ),
            ),
            const SizedBox(height: 8),
            if (state.threats.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: EmptyState(
                    icon: Icons.verified_user, message: 'No active threats. You\'re protected.'),
              )
            else
              ...state.threats.take(3).map((t) => Card(
                    child: ListTile(
                      leading: Icon(
                          t.channel == 'app' ? Icons.android : Icons.link,
                          color: AppColors.forStatus(t.severity)),
                      title: Text(t.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(t.description,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
