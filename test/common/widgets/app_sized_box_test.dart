import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/common/constants/app_spacing.dart';
import 'package:personal_ideal_web/common/widgets/app_sized_box.dart';

void main() {
  testWidgets('AppSizedBox.md uses spacing token', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AppSizedBox.md()),
      ),
    );

    final box = tester.widget<SizedBox>(find.byType(SizedBox));
    expect(box.height, AppSpacing.md);
    expect(box.width, isNull);
  });

  testWidgets('AppSizedBox.xs horizontal sets width', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AppSizedBox.xs(horizontal: true)),
      ),
    );

    final box = tester.widget<SizedBox>(find.byType(SizedBox));
    expect(box.width, AppSpacing.xs);
    expect(box.height, isNull);
  });
}
