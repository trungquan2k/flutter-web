import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/common/keys/widget_key.dart';

void main() {
  group('WidgetKey', () {
    test('key / keyWithSuffix', () {
      expect(WidgetKey.loginEmail.key, Key(WidgetKey.loginEmail.toString()));
      expect(
        WidgetKey.loginPassword.keyWithSuffix('error'),
        Key('${WidgetKey.loginPassword}_error'),
      );
      expect(WidgetKey.showPopup.key, Key('WidgetKey.showPopup'));
    });
  });
}
