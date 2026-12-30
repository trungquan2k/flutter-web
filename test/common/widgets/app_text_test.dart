import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/common/widgets/app_text.dart';

void main() {
  testWidgets('AppText.headline renders data', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AppText.headline('Personal Ideal')),
      ),
    );

    expect(find.text('Personal Ideal'), findsOneWidget);
  });

  testWidgets('AppText selectable uses SelectableText', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppText.body('token-value', selectable: true),
        ),
      ),
    );

    expect(find.byType(SelectableText), findsOneWidget);
    expect(find.text('token-value'), findsOneWidget);
  });
}
