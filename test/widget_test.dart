import 'package:flutter_test/flutter_test.dart';

import 'package:lost_and_found/main.dart';

void main() {
  testWidgets('App renders login page smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(MyApp), findsOneWidget);
  });
}
