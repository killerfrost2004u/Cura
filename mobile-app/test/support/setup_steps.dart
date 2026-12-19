import 'package:flutter_test/flutter_test.dart';

Future<void> tapLabel(WidgetTester tester, String label) async {
  final item = find.text(label);
  await tester.ensureVisible(item);
  await tester.pumpAndSettle();
  await tester.tap(item);
  await tester.pumpAndSettle();
}

Future<void> chooseNormal(WidgetTester tester) async {
  expect(find.text('Choose a mode'), findsOneWidget);
  await tapLabel(tester, 'Normal');
  await tapLabel(tester, 'Use this mode');
}
