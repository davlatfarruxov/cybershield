import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ThreatsScreen extends StatelessWidget {
  const ThreatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final threats = state.threats;

    return Scaffold(
      appBar: AppBar(title: const Text('Threat Alerts')),
      body: threats.isEmpty
          ? const EmptyState(
              icon: Icons.verified_user,
              message: 'No active threats. Stay vigilant!')
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: threats.length,
              itemBuilder: (context, i) {
                final t = threats[i];
                final color = AppColors.forStatus(t.severity);
                return Dismissible(
                  key: ValueKey(t.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => state.dismissThreat(t.id),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha:0.2),
                        borderRadius: BorderRadius.circular(18)),
                    child: const Icon(Icons.check, color: AppColors.success),
                  ),
                  child: Card(
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: color.withValues(alpha:0.15),
                            borderRadius: BorderRadius.circular(10)),
                        child: Icon(
                            t.channel == 'app' ? Icons.android : Icons.link,
                            color: color),
                      ),
                      title: Text(t.title),
                      subtitle: Text(
                          '${t.description}\n${DateFormat.yMMMd().add_jm().format(t.createdAt)}'),
                      isThreeLine: true,
                    ),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 10),
            ),
    );
  }
}
