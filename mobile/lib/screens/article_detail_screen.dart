import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../models/models.dart';

class ArticleDetailScreen extends StatelessWidget {
  final Article article;
  const ArticleDetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(article.title)),
      body: Markdown(
        data: article.body,
        padding: const EdgeInsets.all(20),
        styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
          h2: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          p: const TextStyle(fontSize: 15, height: 1.5),
        ),
      ),
    );
  }
}
