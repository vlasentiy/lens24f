import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lens24f_example/app.dart';
import 'package:lens24f_example/widgets/license_section.dart';

void main() {
  testWidgets('shows demo home', (WidgetTester tester) async {
    await tester.pumpWidget(const Lens24ExampleApp());
    await tester.pump();

    expect(find.text('Card scanner demo'), findsOneWidget);
  });

  testWidgets('license section shows init failure guidance', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LicenseSection(
            expanded: true,
            onExpandedChanged: (_) {},
            usingLicenseKey: true,
            bootstrapping: false,
            initError: 'License string is malformed.',
          ),
        ),
      ),
    );

    expect(find.text('Init failed'), findsOneWidget);
    expect(find.text('License string is malformed.'), findsOneWidget);
    expect(
      find.textContaining('You can still tap Scan a card'),
      findsOneWidget,
    );
  });
}
