import 'package:flutter_test/flutter_test.dart';

import 'package:lens24f_example/app.dart';

void main() {
  testWidgets('shows demo home', (WidgetTester tester) async {
    await tester.pumpWidget(const Lens24ExampleApp());
    await tester.pump();

    expect(find.text('Card scanner demo'), findsOneWidget);
  });
}
