import 'package:flutter_test/flutter_test.dart';
import 'package:send/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const XendApp());
    expect(find.byType(XendApp), findsOneWidget);
  });
}
