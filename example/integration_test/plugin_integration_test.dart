// This is a basic Flutter integration test.
//
// Since integration tests run in a full Flutter application, they can interact
// with the host side of a plugin implementation, unlike Dart unit tests.
//
// For more information about Flutter integration tests, please see
// https://flutter.dev/to/integration-testing

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:lens24f/lens24f.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Lens24f.init reaches native code', (WidgetTester tester) async {
    await Lens24f.init();
  });

  testWidgets('Lens24f.init whitespace license is evaluation mode',
      (WidgetTester tester) async {
    await Lens24f.init(license: '   ');
  });

  testWidgets('Lens24f.init invalid license throws invalid_license',
      (WidgetTester tester) async {
    expect(
      () => Lens24f.init(license: 'not-a-license'),
      throwsA(
        isA<PlatformException>().having(
          (e) => e.code,
          'code',
          'invalid_license',
        ),
      ),
    );
  });
}
