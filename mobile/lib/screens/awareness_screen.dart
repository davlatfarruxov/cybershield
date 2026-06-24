import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'article_detail_screen.dart';

class AwarenessScreen extends StatefulWidget {
  const AwarenessScreen({super.key});

  @override
  State<AwarenessScreen> createState() => _AwarenessScreenState();
}

class _AwarenessScreenState extends State<AwarenessScreen> {
  late Future<List<Article>> _future;
  String _category = 'all';

  @override
  void initState() {
    super.initState();
    _future = context.read<AppState>().loadArticles();
  }

  static const _categories = {
    'all': 'All',
    'phishing': 'Phishing',
    'scams': 'Scams',
    'social-engineering': 'Social eng.',
    'passwords': 'Passwords',
    '2fa': '2FA',
  };

  IconData _iconFor(String icon) {
    switch (icon) {
      case 'phishing':
        return Icons.phishing;
      case 'scam':
        return Icons.money_off;
      case 'social':
        return Icons.groups;
      case 'password':
        return Icons.password;
      case '2fa':
        return Icons.verified_user;
      default:
        return Icons.article;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cyber Awareness')),
      body: FutureBuilder<List<Article>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return EmptyState(icon: Icons.cloud_off, message: 'Couldn\'t load content.\n${snap.error}');
          }
          final all = snap.data ?? [];
          final articles = _category == 'all'
              ? all
              : all.where((a) => a.category == _category).toList();

          return Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: _categories.entries.map((e) {
                    final selected = _category == e.key;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: ChoiceChip(
                        label: Text(e.value),
                        selected: selected,
                        onSelected: (_) => setState(() => _category = e.key),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: articles.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final a = articles[i];
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => ArticleDetailScreen(article: a))),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha:0.15),
                                  borderRadius: BorderRadius.circular(14)),
                              child: Icon(_iconFor(a.icon), color: AppColors.primary),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(a.title,
                                      style: const TextStyle(
                                          fontSize: 16, fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text(a.summary,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha:0.6))),
                                  const SizedBox(height: 6),
                                  Text('${a.readMinutes} min read',
                                      style: const TextStyle(
                                          fontSize: 12, color: AppColors.primary)),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ]),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
