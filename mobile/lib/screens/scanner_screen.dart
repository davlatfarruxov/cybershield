import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ScannerScreen extends StatefulWidget {
  /// Optional pre-filled URL (e.g. from a share intent).
  final String? initialUrl;
  const ScannerScreen({super.key, this.initialUrl});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final _controller = TextEditingController();
  ScanResult? _result;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.initialUrl != null) {
      _controller.text = widget.initialUrl!;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scan(source: 'share'));
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text != null) _controller.text = data!.text!.trim();
  }

  Future<void> _scan({String source = 'manual'}) async {
    final url = _controller.text.trim();
    if (url.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final result = await context.read<AppState>().scan(url, source: source);
      setState(() => _result = result);
      if (result.isDangerous && mounted) _showThreatDialog(result);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Blocking threat alert with "Open anyway" / "Cancel".
  void _showThreatDialog(ScanResult result) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 40),
        title: const Text('⚠ Warning'),
        content: const Text(
            'This link appears suspicious and may be unsafe. We recommend you do not open it.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Open anyway'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Link Scanner')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Paste or share a link to check it for phishing and scams.',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.7))),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              hintText: 'https://example.com',
              prefixIcon: const Icon(Icons.link),
              suffixIcon: IconButton(
                  icon: const Icon(Icons.content_paste), onPressed: _paste),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _loading ? null : () => _scan(),
            icon: _loading
                ? const SizedBox(
                    width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.shield_outlined),
            label: Text(_loading ? 'Scanning…' : 'Scan link'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(color: AppColors.danger)),
          ],
          if (_result != null) ...[
            const SizedBox(height: 24),
            _ResultCard(result: _result!),
          ],
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final ScanResult result;
  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forStatus(result.verdict);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha:0.15),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(children: [
              VerdictBadge(status: result.verdict, text: result.title),
              const Spacer(),
              Text('Risk ${result.score}/100',
                  style: TextStyle(color: color, fontWeight: FontWeight.w700)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.domain,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 8),
                Text(result.explanation),
                if (result.reasons.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Why we flagged this:',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  ...result.reasons.map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Icon(Icons.fiber_manual_record, size: 8, color: color),
                          const SizedBox(width: 8),
                          Expanded(child: Text(r)),
                        ]),
                      )),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
