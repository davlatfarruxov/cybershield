import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cybershield/widgets/common_widgets.dart';

void main() {
  testWidgets('VerdictBadge renders its label', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: VerdictBadge(status: 'dangerous', text: 'Dangerous link'),
      ),
    ));
    expect(find.text('Dangerous link'), findsOneWidget);
  });

  testWidgets('ScoreRing shows its rating label', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: ScoreRing(score: 74, label: 'Good')),
    ));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Good'), findsOneWidget);
  });
}
