import 'package:flutter_test/flutter_test.dart';

import 'package:app/main.dart';

void main() {
  testWidgets('Gallery smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('dotcanvas'), findsOneWidget);
  });
}
