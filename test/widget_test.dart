import 'package:flutter_test/flutter_test.dart';
import 'package:attendease/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AttendEaseApp());
    expect(find.byType(AttendEaseApp), findsOneWidget);
  });
}
