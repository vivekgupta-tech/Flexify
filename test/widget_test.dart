import 'package:flutter_test/flutter_test.dart';

import 'package:flexify/app/app.dart';

void main() {
  testWidgets('FlexifyApp renders', (WidgetTester tester) async {
    await tester.pumpWidget(const FlexifyApp());
    await tester.pumpAndSettle();

    expect(find.text('Flexify'), findsOneWidget);
  });
}
